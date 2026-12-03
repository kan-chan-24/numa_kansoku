#!/usr/bin/env bash
# Renderのビルドコマンド
set -o errexit
bundle install
bin/rails assets:precompile
bin/rails assets:clean
bin/rails db:migrate
