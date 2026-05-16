# frozen_string_literal: true

RSpec.describe Orthoses::Ancestry do
  def build_store(&block)
    Orthoses::Builder.new do
      use Orthoses::Ancestry
      run block
    end.call
  end

  context 'ancestry_format: :materialized_path (default)' do
    let(:store) do
      build_store do
        class TreeNode < ActiveRecord::Base
          has_ancestry
        end
      end
    end

    it 'extends ActiveRecord::Base with Ancestry::HasAncestry' do
      expect(store['ActiveRecord::Base'].to_rbs).to include('extend Ancestry::HasAncestry')
    end

    it 'includes Ancestry::InstanceMethods with type arguments' do
      expect(store['TreeNode'].to_rbs)
        .to include('include Ancestry::InstanceMethods[TreeNode, TreeNode::ActiveRecord_Relation, Integer]')
    end

    it 'extends Ancestry::ClassMethods with type arguments' do
      expect(store['TreeNode'].to_rbs)
        .to include('extend Ancestry::ClassMethods[TreeNode, TreeNode::ActiveRecord_Relation, Integer]')
    end

    it 'extends Ancestry::MaterializedPath with type arguments' do
      expect(store['TreeNode'].to_rbs)
        .to include('extend Ancestry::MaterializedPath[TreeNode, TreeNode::ActiveRecord_Relation, Integer]')
    end

    it 'does not include MaterializedPath2' do
      expect(store['TreeNode'].to_rbs).not_to include('MaterializedPath2')
    end

    it 'includes Ancestry::MaterializedPathPg' do
      expect(store['TreeNode'].to_rbs).to include('include Ancestry::MaterializedPathPg')
    end

    it 'includes Ancestry::MaterializedPath::InstanceMethods with type arguments' do
      expect(store['TreeNode'].to_rbs)
        .to include('include Ancestry::MaterializedPath::InstanceMethods[TreeNode, Integer]')
    end

    it 'includes Ancestry::ClassMethods in ActiveRecord_Relation' do
      expect(store['TreeNode::ActiveRecord_Relation'].to_rbs)
        .to include('include Ancestry::ClassMethods[TreeNode, TreeNode::ActiveRecord_Relation, Integer]')
    end

    it 'includes Ancestry::MaterializedPath in ActiveRecord_Relation' do
      expect(store['TreeNode::ActiveRecord_Relation'].to_rbs)
        .to include('include Ancestry::MaterializedPath[TreeNode, TreeNode::ActiveRecord_Relation, Integer]')
    end
  end

  context 'ancestry_format: :materialized_path2' do
    let(:store) do
      build_store do
        class TreeNode2 < ActiveRecord::Base
          has_ancestry ancestry_format: :materialized_path2
        end
      end
    end

    it 'extends Ancestry::MaterializedPath2 with type arguments' do
      expect(store['TreeNode2'].to_rbs)
        .to include('extend Ancestry::MaterializedPath2[TreeNode2, TreeNode2::ActiveRecord_Relation, Integer]')
    end

    it 'does not extend Ancestry::MaterializedPath' do
      expect(store['TreeNode2'].to_rbs)
        .not_to include('extend Ancestry::MaterializedPath[')
    end

    it 'includes Ancestry::MaterializedPathPg' do
      expect(store['TreeNode2'].to_rbs).to include('include Ancestry::MaterializedPathPg')
    end

    it 'includes Ancestry::MaterializedPath::InstanceMethods with type arguments' do
      expect(store['TreeNode2'].to_rbs)
        .to include('include Ancestry::MaterializedPath::InstanceMethods[TreeNode2, Integer]')
    end

    it 'includes Ancestry::MaterializedPath2::InstanceMethods with type arguments' do
      expect(store['TreeNode2'].to_rbs)
        .to include('include Ancestry::MaterializedPath2::InstanceMethods[Integer]')
    end

    it 'includes Ancestry::MaterializedPath2 in ActiveRecord_Relation' do
      expect(store['TreeNode2::ActiveRecord_Relation'].to_rbs)
        .to include('include Ancestry::MaterializedPath2[TreeNode2, TreeNode2::ActiveRecord_Relation, Integer]')
    end
  end

  context 'when has_ancestry is called on multiple models' do
    let(:store) do
      build_store do
        class MultiNode1 < ActiveRecord::Base
          has_ancestry
        end

        class MultiNode2 < ActiveRecord::Base
          has_ancestry
        end
      end
    end

    it 'adds extend Ancestry::HasAncestry to ActiveRecord::Base only once' do
      count = store['ActiveRecord::Base'].to_rbs.scan('extend Ancestry::HasAncestry').length
      expect(count).to eq(1)
    end

    it 'adds type definitions to each model independently' do
      expect(store['MultiNode1'].to_rbs)
        .to include('include Ancestry::InstanceMethods[MultiNode1, MultiNode1::ActiveRecord_Relation, Integer]')
      expect(store['MultiNode2'].to_rbs)
        .to include('include Ancestry::InstanceMethods[MultiNode2, MultiNode2::ActiveRecord_Relation, Integer]')
    end
  end
end
