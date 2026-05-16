module ActionMailer
  class Base
    def self.descendants
      []
    end
  end
end

FakeColumn = Struct.new(:type, :name, :null, keyword_init: true)
def FakeColumn.columns_hash
  {
    'id' => FakeColumn.new(name: :id, null: false, type: :integer),
    'ancestry' => FakeColumn.new(name: :ancestry, null: true, type: :string),
  }
end

module ::ActiveRecord
  module AttributeMethods::PrimaryKey::ClassMethods
    def get_primary_key(base_name)
      'id'
    end
  end

  module ModelSchema::ClassMethods
    def load_schema
    end

    def columns_hash
      FakeColumn.columns_hash
    end

    def attribute_types
      FakeColumn.columns_hash
    end

    def table_exists?
      true
    end
  end
end

module ActiveModel
  module AttributeRegistration
    module ClassMethods
      def attribute_types
        FakeColumn.columns_hash
      end
    end
  end
end
