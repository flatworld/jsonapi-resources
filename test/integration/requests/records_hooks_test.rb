require File.expand_path('../../../test_helper', __FILE__)

# Applications authorize reads by overriding `records` and `records_for` (pundit-resources does both). If a read
# path stops calling them, responses contain records the user may not see and nothing else fails.
class RecordsHooksTest < ActionDispatch::IntegrationTest
  def setup
    JSONAPI.configuration.json_key_format = :underscored_key
    JSONAPI.configuration.route_format = :underscored_route
  end

  def hide_related_records
    hook = lambda do |relation_name, _options = {}|
      related = _model.public_send(relation_name)
      related.respond_to?(:none) ? related.none : nil
    end
    PostResource.send(:define_method, :records_for, &hook)
    yield
  ensure
    PostResource.send(:remove_method, :records_for)
  end

  def hide_posts
    PostResource.define_singleton_method(:records) { |_options = {}| Post.none }
    yield
  ensure
    PostResource.singleton_class.send(:remove_method, :records)
  end

  def get_json(path)
    get path, headers: { 'Accept' => JSONAPI::MEDIA_TYPE }
    assert_equal 200, status
    json_response
  end

  def test_included_records_use_records_for
    path = '/posts/1?include=comments,author'
    assert_equal %w(comments people), get_json(path)['included'].map { |record| record['type'] }.uniq.sort

    hide_related_records do
      response = get_json(path)
      assert_nil response['included']
      assert_equal [], response['data']['relationships']['comments']['data']
    end
  end

  def test_related_records_use_records_for
    refute_empty get_json('/posts/1/comments')['data']
    refute_nil get_json('/posts/1/author')['data']

    hide_related_records do
      assert_equal [], get_json('/posts/1/comments')['data']
      assert_nil get_json('/posts/1/author')['data']
    end
  end

  def test_related_record_count_uses_records_for
    JSONAPI.configuration.top_level_meta_include_record_count = true
    assert_operator get_json('/posts/1/comments')['meta']['record_count'], :>, 0

    hide_related_records do
      assert_equal 0, get_json('/posts/1/comments')['meta']['record_count']
    end
  ensure
    JSONAPI.configuration.top_level_meta_include_record_count = false
  end

  def test_relationship_ids_use_records_for
    refute_empty get_json('/posts/1/relationships/comments')['data']

    hide_related_records do
      assert_equal [], get_json('/posts/1/relationships/comments')['data']
    end
  end

  def test_primary_records_use_records
    refute_empty get_json('/posts')['data']

    hide_posts do
      assert_equal [], get_json('/posts')['data']

      get '/posts/1', headers: { 'Accept' => JSONAPI::MEDIA_TYPE }
      assert_equal 404, status
    end
  end
end
