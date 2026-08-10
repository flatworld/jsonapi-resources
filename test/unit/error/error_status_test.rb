require File.expand_path('../../../test_helper', __FILE__)

class ErrorStatusTest < ActiveSupport::TestCase
  def test_status_code_for_unprocessable_entity
    assert_equal '422', JSONAPI::Error.status_code_for(:unprocessable_entity)
  end

  def test_status_code_for_unprocessable_content
    assert_equal '422', JSONAPI::Error.status_code_for(:unprocessable_content)
  end

  def test_error_initialize_accepts_unprocessable_entity
    error = JSONAPI::Error.new(status: :unprocessable_entity, title: 'Invalid')
    assert_equal '422', error.status
  end

  def test_save_failed_errors_report_422
    status = JSONAPI::Exceptions::SaveFailed.new.errors.first.status
    assert_equal '422', status
  end

  def test_validation_errors_report_422
    post = Post.new
    post.valid?
    resource = PostResource.new(post, nil)
    status = JSONAPI::Exceptions::ValidationErrors.new(resource).errors.first.status

    assert_equal '422', status
  end

  def test_warn_deprecated_does_not_raise
    assert_nothing_raised do
      JSONAPI.warn_deprecated('jsonapi-resources deprecation smoke test')
    end
  end

  def test_resource_controller_metal_loads_without_force_ssl
    assert defined?(JSONAPI::ResourceControllerMetal)
    assert_includes JSONAPI::ResourceControllerMetal.ancestors, ActionController::Metal

    # ForceSSL is only included for Action Pack < 6.1; on newer Rails it must stay absent.
    return if Gem::Requirement.new('< 6.1').satisfied_by?(ActionPack.gem_version)

    refute_includes JSONAPI::ResourceControllerMetal.ancestors.map(&:to_s), 'ActionController::ForceSSL'
  end
end
