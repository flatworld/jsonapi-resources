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

  def test_resource_controller_metal_loads_without_force_ssl
    assert defined?(JSONAPI::ResourceControllerMetal)
    assert_includes JSONAPI::ResourceControllerMetal.ancestors, ActionController::Metal
    refute_includes JSONAPI::ResourceControllerMetal.ancestors.map(&:to_s), 'ActionController::ForceSSL'
  end
end
