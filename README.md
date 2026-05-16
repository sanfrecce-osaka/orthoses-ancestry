# Orthoses::Ancestry

[Orthoses](https://github.com/ksss/orthoses) extension for [Ancestry](https://github.com/stefankroes/ancestry).
Orthoses::Ancestry automatically generates RBS for methods added by Ancestry.

```rb
Node.first!.children #=> Node::ActiveRecord_Relation
```

## Installation

Install the gem and add to the application's Gemfile by executing:

```bash
bundle add orthoses-ancestry
```

If bundler is not being used to manage dependencies, install the gem by executing:

```bash
gem install orthoses-ancestry
```

## Usage

ancestry depends on rails.
orthoses-ancestry is strongly recommended to use with [orthoses-rails](https://github.com/ksss/orthoses-rails).

```rb
use Orthoses::Ancestry
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake spec` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/sanfrecce-osaka/orthoses-ancestry. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [code of conduct](https://github.com/sanfrecce-osaka/orthoses-ancestry/blob/main/CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the Orthoses::Ancestry project's codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/sanfrecce-osaka/orthoses-ancestry/blob/main/CODE_OF_CONDUCT.md).
