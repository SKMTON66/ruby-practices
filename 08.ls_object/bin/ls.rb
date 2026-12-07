#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../lib/ls_command'
require 'optparse'

options = ARGV.getopts('a', 'r', 'l')

puts LsCommand.new(options).run
