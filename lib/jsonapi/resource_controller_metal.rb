module JSONAPI
  class ResourceControllerMetal < ActionController::Metal
    # ActionController::ForceSSL was removed in Rails 8.0.
    # It only existed for Action Pack < 6.1; force_ssl is now on ActionController::Base.
    FORCE_SSL_MODULE = if Gem::Requirement.new('< 6.1').satisfied_by?(ActionPack.gem_version)
                         defined?(ActionController::ForceSSL) ? ActionController::ForceSSL : nil
                       end

    MODULES = [
      AbstractController::Rendering,
      ActionController::Rendering,
      ActionController::Renderers::All,
      ActionController::StrongParameters,
      FORCE_SSL_MODULE,
      ActionController::Instrumentation,
      JSONAPI::ActsAsResourceController
    ].compact.freeze

    MODULES.each do |mod|
      include mod
    end
  end
end
