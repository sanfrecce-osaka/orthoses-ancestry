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

    context 'cattr_reader (instance_reader: false)' do
      it 'generates ancestry_column as a class method returning Symbol' do
        expect(store['TreeNode'].to_rbs).to include('def self.ancestry_column: () -> Symbol')
      end

      it 'does not generate ancestry_column as an instance method' do
        expect(store['TreeNode'].to_rbs).not_to include('def ancestry_column:')
      end

      it 'generates ancestry_delimiter as a class method returning String' do
        expect(store['TreeNode'].to_rbs).to include('def self.ancestry_delimiter: () -> String')
      end

      it 'does not generate ancestry_delimiter as an instance method' do
        expect(store['TreeNode'].to_rbs).not_to include('def ancestry_delimiter:')
      end

      it 'generates ancestry_base_class as a class method returning singleton type' do
        expect(store['TreeNode'].to_rbs).to include('def self.ancestry_base_class: () -> singleton(TreeNode)')
      end

      it 'does not generate ancestry_base_class as an instance method' do
        expect(store['TreeNode'].to_rbs).not_to include('def ancestry_base_class:')
      end
    end

    context 'cattr_accessor :touch_ancestors (always)' do
      it 'generates class getter returning bool' do
        expect(store['TreeNode'].to_rbs).to include('def self.touch_ancestors: () -> bool')
      end

      it 'generates instance getter returning bool' do
        expect(store['TreeNode'].to_rbs).to include('def touch_ancestors: () -> bool')
      end

      it 'generates class setter returning bool' do
        expect(store['TreeNode'].to_rbs).to include('def self.touch_ancestors=: (bool val) -> bool')
      end

      it 'generates instance setter returning bool' do
        expect(store['TreeNode'].to_rbs).to include('def touch_ancestors=: (bool val) -> bool')
      end
    end

    context 'cattr_accessor :depth_cache_column (cache_depth: not specified)' do
      it 'does not generate depth_cache_column' do
        expect(store['TreeNode'].to_rbs).not_to include('depth_cache_column')
      end
    end

    context 'cattr_accessor :counter_cache_column (counter_cache: not specified)' do
      it 'does not generate counter_cache_column' do
        expect(store['TreeNode'].to_rbs).not_to include('counter_cache_column')
      end
    end

    context 'attribute :ancestry without Orthoses::Rails::Application' do
      it 'does not generate ancestry accessor' do
        expect(store['TreeNode'].to_rbs).not_to include('attr_accessor ancestry:')
      end
    end

    context 'alias_method :apply_orphan_strategy' do
      context 'orphan_strategy not specified (default: :destroy)' do
        it 'generates alias to apply_orphan_strategy_destroy' do
          expect(store['TreeNode'].to_rbs).to include('alias apply_orphan_strategy apply_orphan_strategy_destroy')
        end
      end

      context 'orphan_strategy: :destroy' do
        it 'generates alias to apply_orphan_strategy_destroy' do
          store = build_store do
            class OrphanDestroyNode < ActiveRecord::Base
              has_ancestry orphan_strategy: :destroy
            end
          end
          expect(store['OrphanDestroyNode'].to_rbs)
            .to include('alias apply_orphan_strategy apply_orphan_strategy_destroy')
        end
      end

      context 'orphan_strategy: :rootify' do
        it 'generates alias to apply_orphan_strategy_rootify' do
          store = build_store do
            class OrphanRootifyNode < ActiveRecord::Base
              has_ancestry orphan_strategy: :rootify
            end
          end
          expect(store['OrphanRootifyNode'].to_rbs)
            .to include('alias apply_orphan_strategy apply_orphan_strategy_rootify')
        end
      end

      context 'orphan_strategy: :adopt' do
        it 'generates alias to apply_orphan_strategy_adopt' do
          store = build_store do
            class OrphanAdoptNode < ActiveRecord::Base
              has_ancestry orphan_strategy: :adopt
            end
          end
          expect(store['OrphanAdoptNode'].to_rbs)
            .to include('alias apply_orphan_strategy apply_orphan_strategy_adopt')
        end
      end

      context 'orphan_strategy: :restrict' do
        it 'generates alias to apply_orphan_strategy_restrict' do
          store = build_store do
            class OrphanRestrictNode < ActiveRecord::Base
              has_ancestry orphan_strategy: :restrict
            end
          end
          expect(store['OrphanRestrictNode'].to_rbs)
            .to include('alias apply_orphan_strategy apply_orphan_strategy_restrict')
        end
      end

      context 'orphan_strategy: :none' do
        let(:store) do
          build_store do
            class OrphanNoneNode < ActiveRecord::Base
              has_ancestry orphan_strategy: :none
            end
          end
        end

        it 'does not generate apply_orphan_strategy (no alias is created)' do
          expect(store['OrphanNoneNode'].to_rbs).not_to include('apply_orphan_strategy')
        end
      end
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

    it 'generates ancestry_column returning Symbol' do
      expect(store['TreeNode2'].to_rbs).to include('def self.ancestry_column: () -> Symbol')
    end

    it 'generates touch_ancestors returning bool' do
      expect(store['TreeNode2'].to_rbs).to include('def self.touch_ancestors: () -> bool')
    end
  end

  context 'ancestry_column option' do
    context 'ancestry_column: not specified (default: :ancestry)' do
      it 'generates ancestry_column returning Symbol' do
        store = build_store do
          class AncestryColumnDefaultNode < ActiveRecord::Base
            has_ancestry
          end
        end
        expect(store['AncestryColumnDefaultNode'].to_rbs)
          .to include('def self.ancestry_column: () -> Symbol')
      end
    end

    context 'ancestry_column: with a custom Symbol value' do
      it 'generates ancestry_column returning Symbol' do
        store = build_store do
          class AncestryColumnCustomNode < ActiveRecord::Base
            has_ancestry ancestry_column: :parent_ancestry
          end
        end
        expect(store['AncestryColumnCustomNode'].to_rbs)
          .to include('def self.ancestry_column: () -> Symbol')
      end
    end

    context 'ancestry_column: with a custom String value' do
      it 'generates ancestry_column returning Symbol' do
        store = build_store do
          class AncestryColumnStringNode < ActiveRecord::Base
            has_ancestry ancestry_column: 'parent_ancestry'
          end
        end
        expect(store['AncestryColumnStringNode'].to_rbs)
          .to include('def self.ancestry_column: () -> Symbol')
      end
    end
  end

  context 'cache_depth option' do
    context 'cache_depth: not specified' do
      it 'does not generate depth_cache_column' do
        store = build_store do
          class CacheDepthNilNode < ActiveRecord::Base
            has_ancestry
          end
        end
        expect(store['CacheDepthNilNode'].to_rbs).not_to include('depth_cache_column')
      end
    end

    context 'cache_depth: true' do
      let(:store) do
        build_store do
          class WithCacheDepthNode < ActiveRecord::Base
            has_ancestry cache_depth: true
          end
        end
      end

      it 'generates class getter for depth_cache_column returning String' do
        expect(store['WithCacheDepthNode'].to_rbs).to include('def self.depth_cache_column: () -> String')
      end

      it 'generates instance getter for depth_cache_column returning String' do
        expect(store['WithCacheDepthNode'].to_rbs).to include('def depth_cache_column: () -> String')
      end

      it 'generates class setter for depth_cache_column returning String' do
        expect(store['WithCacheDepthNode'].to_rbs).to include('def self.depth_cache_column=: (String val) -> String')
      end

      it 'generates instance setter for depth_cache_column returning String' do
        expect(store['WithCacheDepthNode'].to_rbs).to include('def depth_cache_column=: (String val) -> String')
      end
    end

    context 'cache_depth: with a custom Symbol column name' do
      let(:store) do
        build_store do
          class CacheDepthSymbolNode < ActiveRecord::Base
            has_ancestry cache_depth: :my_depth
          end
        end
      end

      it 'generates class getter for depth_cache_column returning String' do
        expect(store['CacheDepthSymbolNode'].to_rbs).to include('def self.depth_cache_column: () -> String')
      end

      it 'generates instance getter for depth_cache_column returning String' do
        expect(store['CacheDepthSymbolNode'].to_rbs).to include('def depth_cache_column: () -> String')
      end

      it 'generates class setter for depth_cache_column returning String' do
        expect(store['CacheDepthSymbolNode'].to_rbs).to include('def self.depth_cache_column=: (String val) -> String')
      end

      it 'generates instance setter for depth_cache_column returning String' do
        expect(store['CacheDepthSymbolNode'].to_rbs).to include('def depth_cache_column=: (String val) -> String')
      end
    end

    context 'cache_depth: with a custom String column name' do
      let(:store) do
        build_store do
          class CacheDepthStringNode < ActiveRecord::Base
            has_ancestry cache_depth: 'my_depth'
          end
        end
      end

      it 'generates class getter for depth_cache_column returning String' do
        expect(store['CacheDepthStringNode'].to_rbs).to include('def self.depth_cache_column: () -> String')
      end

      it 'generates instance getter for depth_cache_column returning String' do
        expect(store['CacheDepthStringNode'].to_rbs).to include('def depth_cache_column: () -> String')
      end

      it 'generates class setter for depth_cache_column returning String' do
        expect(store['CacheDepthStringNode'].to_rbs).to include('def self.depth_cache_column=: (String val) -> String')
      end

      it 'generates instance setter for depth_cache_column returning String' do
        expect(store['CacheDepthStringNode'].to_rbs).to include('def depth_cache_column=: (String val) -> String')
      end
    end

    context 'cache_depth: :virtual' do
      it 'does not generate depth_cache_column (cattr_accessor is not called)' do
        store = build_store do
          class WithVirtualCacheDepthNode < ActiveRecord::Base
            has_ancestry cache_depth: :virtual
          end
        end
        expect(store['WithVirtualCacheDepthNode'].to_rbs).not_to include('depth_cache_column')
      end
    end
  end

  context 'counter_cache option' do
    context 'counter_cache: not specified' do
      it 'does not generate counter_cache_column' do
        store = build_store do
          class CounterCacheNilNode < ActiveRecord::Base
            has_ancestry
          end
        end
        expect(store['CounterCacheNilNode'].to_rbs).not_to include('counter_cache_column')
      end
    end

    context 'counter_cache: true' do
      let(:store) do
        build_store do
          class WithCounterCacheNode < ActiveRecord::Base
            has_ancestry counter_cache: true
          end
        end
      end

      it 'generates class getter for counter_cache_column returning String' do
        expect(store['WithCounterCacheNode'].to_rbs).to include('def self.counter_cache_column: () -> String')
      end

      it 'generates instance getter for counter_cache_column returning String' do
        expect(store['WithCounterCacheNode'].to_rbs).to include('def counter_cache_column: () -> String')
      end

      it 'generates class setter for counter_cache_column returning String' do
        expect(store['WithCounterCacheNode'].to_rbs).to include('def self.counter_cache_column=: (String val) -> String')
      end

      it 'generates instance setter for counter_cache_column returning String' do
        expect(store['WithCounterCacheNode'].to_rbs).to include('def counter_cache_column=: (String val) -> String')
      end
    end

    context 'counter_cache: with a custom String value' do
      let(:store) do
        build_store do
          class CounterCacheStringNode < ActiveRecord::Base
            has_ancestry counter_cache: 'my_count'
          end
        end
      end

      it 'generates class getter for counter_cache_column returning String' do
        expect(store['CounterCacheStringNode'].to_rbs).to include('def self.counter_cache_column: () -> String')
      end

      it 'generates instance getter for counter_cache_column returning String' do
        expect(store['CounterCacheStringNode'].to_rbs).to include('def counter_cache_column: () -> String')
      end

      it 'generates class setter for counter_cache_column returning String' do
        expect(store['CounterCacheStringNode'].to_rbs).to include('def self.counter_cache_column=: (String val) -> String')
      end

      it 'generates instance setter for counter_cache_column returning String' do
        expect(store['CounterCacheStringNode'].to_rbs).to include('def counter_cache_column=: (String val) -> String')
      end
    end

    context 'counter_cache: with a custom Symbol value' do
      let(:store) do
        build_store do
          class CounterCacheSymbolNode < ActiveRecord::Base
            has_ancestry counter_cache: :my_count
          end
        end
      end

      it 'generates class getter for counter_cache_column returning String' do
        expect(store['CounterCacheSymbolNode'].to_rbs).to include('def self.counter_cache_column: () -> String')
      end

      it 'generates instance getter for counter_cache_column returning String' do
        expect(store['CounterCacheSymbolNode'].to_rbs).to include('def counter_cache_column: () -> String')
      end

      it 'generates class setter for counter_cache_column returning String' do
        expect(store['CounterCacheSymbolNode'].to_rbs).to include('def self.counter_cache_column=: (String val) -> String')
      end

      it 'generates instance setter for counter_cache_column returning String' do
        expect(store['CounterCacheSymbolNode'].to_rbs).to include('def counter_cache_column=: (String val) -> String')
      end
    end
  end

  context 'ancestry_format option' do
    context 'ancestry_format: not specified (depends on Ancestry.default_ancestry_format)' do
      context 'Ancestry.default_ancestry_format = :materialized_path' do
        around do |example|
          original = Ancestry.default_ancestry_format
          Ancestry.default_ancestry_format = :materialized_path
          example.run
          Ancestry.default_ancestry_format = original
        end

        it 'extends MaterializedPath' do
          store = build_store do
            class AncestryFormatDefaultMPNode < ActiveRecord::Base
              has_ancestry
            end
          end
          expect(store['AncestryFormatDefaultMPNode'].to_rbs)
            .to include('extend Ancestry::MaterializedPath[AncestryFormatDefaultMPNode, AncestryFormatDefaultMPNode::ActiveRecord_Relation, Integer]')
        end

        it 'does not include MaterializedPath2' do
          store = build_store do
            class AncestryFormatDefaultMPNode < ActiveRecord::Base
              has_ancestry
            end
          end
          expect(store['AncestryFormatDefaultMPNode'].to_rbs).not_to include('MaterializedPath2')
        end
      end

      context 'Ancestry.default_ancestry_format = :materialized_path2' do
        around do |example|
          original = Ancestry.default_ancestry_format
          Ancestry.default_ancestry_format = :materialized_path2
          example.run
          Ancestry.default_ancestry_format = original
        end

        it 'extends MaterializedPath2' do
          store = build_store do
            class AncestryFormatDefaultMP2Node < ActiveRecord::Base
              has_ancestry
            end
          end
          expect(store['AncestryFormatDefaultMP2Node'].to_rbs)
            .to include('extend Ancestry::MaterializedPath2[AncestryFormatDefaultMP2Node, AncestryFormatDefaultMP2Node::ActiveRecord_Relation, Integer]')
        end

        it 'does not extend MaterializedPath' do
          store = build_store do
            class AncestryFormatDefaultMP2Node < ActiveRecord::Base
              has_ancestry
            end
          end
          expect(store['AncestryFormatDefaultMP2Node'].to_rbs)
            .not_to include('extend Ancestry::MaterializedPath[')
        end
      end
    end

    context 'when ancestry_format: :materialized_path is explicitly specified' do
      let(:store) do
        build_store do
          class AncestryFormatMPNode < ActiveRecord::Base
            has_ancestry ancestry_format: :materialized_path
          end
        end
      end

      it 'extends MaterializedPath' do
        expect(store['AncestryFormatMPNode'].to_rbs)
          .to include('extend Ancestry::MaterializedPath[AncestryFormatMPNode, AncestryFormatMPNode::ActiveRecord_Relation, Integer]')
      end

      it 'does not include MaterializedPath2' do
        expect(store['AncestryFormatMPNode'].to_rbs).not_to include('MaterializedPath2')
      end
    end

    context 'when ancestry_format: :materialized_path2 is explicitly specified' do
      let(:store) do
        build_store do
          class AncestryFormatMP2Node < ActiveRecord::Base
            has_ancestry ancestry_format: :materialized_path2
          end
        end
      end

      it 'extends MaterializedPath2' do
        expect(store['AncestryFormatMP2Node'].to_rbs)
          .to include('extend Ancestry::MaterializedPath2[AncestryFormatMP2Node, AncestryFormatMP2Node::ActiveRecord_Relation, Integer]')
      end

      it 'does not extend MaterializedPath' do
        expect(store['AncestryFormatMP2Node'].to_rbs)
          .not_to include('extend Ancestry::MaterializedPath[')
      end
    end
  end

  context 'when used with Orthoses::Rails::Application' do
    def build_store_with_rails_app(&block)
      Orthoses::Builder.new do
        use Orthoses::Ancestry
        use Orthoses::Rails::Application
        run block
      end.call
    end

    let(:store) do
      build_store_with_rails_app do
        class WithRailsAppNode < ActiveRecord::Base
          has_ancestry
        end
      end
    end

    it 'generates include declaration for InstanceMethods' do
      expect(store['WithRailsAppNode'].to_rbs)
        .to include('include Ancestry::InstanceMethods[WithRailsAppNode, WithRailsAppNode::ActiveRecord_Relation, Integer]')
    end

    it 'generates extend declaration for ClassMethods' do
      expect(store['WithRailsAppNode'].to_rbs)
        .to include('extend Ancestry::ClassMethods[WithRailsAppNode, WithRailsAppNode::ActiveRecord_Relation, Integer]')
    end

    it 'generates extend declaration for MaterializedPath' do
      expect(store['WithRailsAppNode'].to_rbs)
        .to include('extend Ancestry::MaterializedPath[WithRailsAppNode, WithRailsAppNode::ActiveRecord_Relation, Integer]')
    end

    it 'includes ClassMethods in ActiveRecord_Relation' do
      expect(store['WithRailsAppNode::ActiveRecord_Relation'].to_rbs)
        .to include('include Ancestry::ClassMethods[WithRailsAppNode, WithRailsAppNode::ActiveRecord_Relation, Integer]')
    end

    it 'generates ancestry_column returning Symbol (orthoses-ancestry responsibility)' do
      expect(store['WithRailsAppNode'].to_rbs).to include('def self.ancestry_column: () -> Symbol')
    end

    it 'generates ancestry_delimiter returning String (orthoses-ancestry responsibility)' do
      expect(store['WithRailsAppNode'].to_rbs).to include('def self.ancestry_delimiter: () -> String')
    end

    it 'generates ancestry_base_class returning singleton type (orthoses-ancestry responsibility)' do
      expect(store['WithRailsAppNode'].to_rbs)
        .to include('def self.ancestry_base_class: () -> singleton(WithRailsAppNode)')
    end

    it 'generates touch_ancestors returning bool (orthoses-ancestry responsibility)' do
      rbs = store['WithRailsAppNode'].to_rbs
      expect(rbs).to include('def self.touch_ancestors: () -> bool')
      expect(rbs).to include('def touch_ancestors: () -> bool')
    end

    context 'attribute :ancestry (ActiveRecord attribute method)' do
      it 'generates ancestry accessor via Orthoses::ActiveRecord::GeneratedAttributeMethods' do
        expect(store['WithRailsAppNode::GeneratedAttributeMethods'].to_rbs)
          .to include('attr_accessor ancestry: ::String?')
      end
    end

    context 'alias_method :apply_orphan_strategy' do
      it 'generates as an alias' do
        expect(store['WithRailsAppNode'].to_rbs)
          .to include('alias apply_orphan_strategy apply_orphan_strategy_destroy')
      end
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

    it 'generates ancestry_base_class with correct singleton type for each model' do
      expect(store['MultiNode1'].to_rbs)
        .to include('def self.ancestry_base_class: () -> singleton(MultiNode1)')
      expect(store['MultiNode2'].to_rbs)
        .to include('def self.ancestry_base_class: () -> singleton(MultiNode2)')
    end
  end
end
