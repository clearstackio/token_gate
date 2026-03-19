# frozen_string_literal: true

module TokenGate
  class Engine < ::Rails::Engine
    isolate_namespace TokenGate

    initializer "token_gate.autoload" do |app|
      app.config.autoload_paths += [root.join("lib").to_s]
    end
  end
end
