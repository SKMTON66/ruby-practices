# frozen_string_literal: true

require_relative 'file_entry'

class LsCommand
  COLUMN_COUNT = 3

  def initialize(options)
    @options = options
    @file_entries = collect_files.map { |file| FileEntry.new(file) }
  end

  def run
    @options['l'] ? format_long : format_normal
  end

  private

  def collect_files
    base_files = @options['a'] ? Dir.entries('.').sort : Dir.glob('*')
    @options['r'] ? base_files.reverse : base_files
  end

  def format_normal
    rows = create_rows
    width = calc_max_width(:name) + 4
    rows.transpose.map do |row_files|
      row_files.compact.map { |file| file.ljust(width) }.join
    end
  end

  def create_rows
    file_names = @file_entries.map(&:name)
    row_count = (file_names.length / COLUMN_COUNT) + (file_names.length % COLUMN_COUNT)
    file_names.each_slice(row_count).map do |sliced_files|
      sliced_files << nil while sliced_files.length < row_count
      sliced_files
    end
  end

  def calc_max_width(method)
    @file_entries.map { |entry| entry.public_send(method).to_s }.max_by(&:length).length
  end

  def format_long
    link_count_width = calc_max_width(:link_count) + 1
    user_name_width = calc_max_width(:user_name) + 1
    group_name_width = calc_max_width(:group_name) + 2
    file_size_width = calc_max_width(:file_size) + 2
    lines = @file_entries.map do |entry|
      [
        entry.file_type,
        entry.permissions,
        entry.link_count.to_s.rjust(link_count_width),
        entry.user_name.rjust(user_name_width),
        entry.group_name.rjust(group_name_width),
        entry.file_size.to_s.rjust(file_size_width),
        entry.time_date,
        entry.name
      ].join
    end
    ["total #{@file_entries.sum(&:blocks)}", *lines]
  end
end
