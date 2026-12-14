# Grape route construction in grape-swagger’s tests

[Commitkin](https://www.commitkin.com) runs this focused downstream check against the [Grape demo](https://github.com/commitkin/demo-grape). This independent replay covers a test helper used by grape-swagger’s development-branch CI job. It establishes no application or released-version regression.

## Frozen inputs

* [grape-swagger at 76dd115](https://github.com/ruby-grape/grape-swagger/tree/76dd115eaa1a229ec63520f7bb9aeb1b501d115e) supplies the unmodified library, gemspec, RSpec configuration, spec helper, support files and two spec files. The upstream helper sets seed 40834.
* [Grape #2774](https://github.com/ruby-grape/grape/pull/2774) changed how the route constructor gets `forward_match:`. Demo base `f97fa2e29332887008053587c24f46341ac4dacf` contains the packaged files and specs from `927feecf7e1a68dd5215c79aa7f1aba28287e2ed`. Demo head `56d0536a3ce367f4da26f0f2c0a503b230ac0363` applies the full diff of `4b086380903b011609921a129d8cc9ebd9a404c5`, whose tree matches merge `b9f6e8dca0577d83188eb5ba32f9a4be8bd3d8d7`. Both development gems report 4.0.0.
* The original CI selected Grape HEAD from Git. This focused Gemfile replaces that moving source with a RubyGems 4.0.0 preparation pin, uses the published grape-swagger-entity and omits unrelated tooling. The reconstructed lockfile fixes the remaining dependencies. Commitkin installs each local build in a fresh directory and overrides the preparation pin before testing. The added [provenance hook](demo/provenance.rb) checks loaded paths and the installed archive against the supplied gem. The published Grape gem alone cannot reproduce this comparison.
* The generated workflow pins x86-64 Linux, Ruby 3.4.8 and Bundler 2.6.9 in `ruby:3.4.8-bookworm@sha256:414d93f64867bcb587aefa61cb77141a2464f0bb9cff30a05044c6341c0a9450`.

## Command inside each prepared Commitkin attempt

```sh
bundle exec rspec --require ./demo/provenance.rb spec/lib/operation_id_spec.rb spec/lib/move_params_spec.rb
```

For the separate control, apply `git apply demo/control.patch` to a fresh consumer copy and run the same command with the candidate gem. The patch takes only the route constructor call from [grape-swagger #982](https://github.com/ruby-grape/grape-swagger/pull/982) at `aee6aa08e7cf012d4d512c9aec742182788503b6`. The replay has a single Grape version, so the call goes directly in the existing branch. The pattern still requires `format: nil` here. The later pattern and endpoint changes are outside this comparison.
