# frozen_string_literal: true

require 'etc'

class FileEntry
  FILE_TYPE_TABLE = {
    '01' => 'p',
    '02' => 'c',
    '04' => 'd',
    '06' => 'b',
    '10' => '-',
    '12' => 'l',
    '14' => 's'
  }.freeze

  PERMISSION_TABLE = {
    '0' => '---',
    '1' => '--x',
    '2' => '-w-',
    '3' => '-wx',
    '4' => 'r--',
    '5' => 'r-x',
    '6' => 'rw-',
    '7' => 'rwx'
  }.freeze

  attr_reader :name

  def initialize(name)
    @name = name
    @file_stat = File.stat(name)
  end

  def file_mode = @file_stat.mode.to_s(8).rjust(6, '0')
  def file_type = FILE_TYPE_TABLE[file_mode[0, 2]]
  def permissions = file_mode[-3, 3].chars.map { |n| PERMISSION_TABLE[n] }.join
  def link_count = @file_stat.nlink
  def user_name = Etc.getpwuid(@file_stat.uid).name
  def group_name = Etc.getgrgid(@file_stat.gid).name
  def file_size = @file_stat.size
  def time_date = @file_stat.mtime.strftime(' %_m %e %R ')
  def blocks = @file_stat.blocks
end
