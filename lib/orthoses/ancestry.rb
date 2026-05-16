# frozen_string_literal: true

require_relative 'ancestry/version'

module Orthoses
  class Ancestry
    def initialize(loader)
      @loader = loader
    end

    def call
      tracer = CallTracer::Lazy.new
      store = tracer.trace('Ancestry::HasAncestry#has_ancestry') do
        @loader.call
      end

      tracer.captures.each do |capture|
        base_name = Utils.module_name(capture.method.receiver) or next
        rel = "#{base_name}::ActiveRecord_Relation"

        options = capture.argument[:options] || {}
        ancestry_format = options[:ancestry_format] || ::Ancestry.default_ancestry_format

        has_ancestry_sig = 'extend Ancestry::HasAncestry'
        unless store['ActiveRecord::Base'].body.include?(has_ancestry_sig)
          store['ActiveRecord::Base'] << has_ancestry_sig
        end

        store[base_name] << "include Ancestry::InstanceMethods[#{base_name}, #{rel}, Integer]"
        store[base_name] << "extend Ancestry::ClassMethods[#{base_name}, #{rel}, Integer]"

        if ancestry_format == :materialized_path2
          store[base_name] << "extend Ancestry::MaterializedPath2[#{base_name}, #{rel}, Integer]"
          store[base_name] << 'include Ancestry::MaterializedPathPg'
          store[base_name] << "include Ancestry::MaterializedPath::InstanceMethods[#{base_name}, Integer]"
          store[base_name] << 'include Ancestry::MaterializedPath2::InstanceMethods[Integer]'

          store[rel] << "include Ancestry::ClassMethods[#{base_name}, #{rel}, Integer]"
          store[rel] << "include Ancestry::MaterializedPath2[#{base_name}, #{rel}, Integer]"
        else
          store[base_name] << "extend Ancestry::MaterializedPath[#{base_name}, #{rel}, Integer]"
          store[base_name] << 'include Ancestry::MaterializedPathPg'
          store[base_name] << "include Ancestry::MaterializedPath::InstanceMethods[#{base_name}, Integer]"

          store[rel] << "include Ancestry::ClassMethods[#{base_name}, #{rel}, Integer]"
          store[rel] << "include Ancestry::MaterializedPath[#{base_name}, #{rel}, Integer]"
        end
      end

      store
    end
  end
end
