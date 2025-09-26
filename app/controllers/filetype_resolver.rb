# encoding: utf-8
class FiletypeResolver
  ICON_EXTENTION = 'png'

  DEFAULT = 'default'

  DEFAULT_DIMENSIONS = '72_32'

  FORMATS = {
    f2: DEFAULT_DIMENSIONS,
    f4: '256_32'
  }

  PATH = '/assets/filetypes/'

  EXTENSION = {
    'doc'  => 'docx_mac',
    'docx' => 'docx_mac',
    'gif'  => 'gif',
    'html'  => 'html',
    'htm'  => 'html',
    'jpg'  => 'jpeg',
    'jpeg'  => 'jpeg',
    'pdf'  => 'pdf',
    'png'  => 'png',
    'ppt'  => 'pptx_mac',
    'pptx'  => 'pptx',
    'rar'  => 'rar',
    'txt'  => 'text',
    'xls'  => 'xlsx_mac',
    'xlsx'  => 'xlsx_mac',
    'zip'  => 'zip'
  }

  def self.icon_for_file(filename, dim = DEFAULT_DIMENSIONS)
    dim = FORMATS[dim] if dim.is_a?(Symbol)

    extention = filename.index('.') ? filename.split('.')[-1].downcase : nil

    PATH +
      if extention && EXTENSION.key?(extention)
        EXTENSION[extention] + '-' + dim
      else
        DEFAULT
      end +
      '.' + ICON_EXTENTION
  end
end
# == Schema Information
#
# Table name: addresses
#
#  id             :integer(4)      not null, primary key
#  street         :string(255)
#  number         :string(255)
#  postcode       :string(255)
#  place          :string(255)
#  country        :string(255)
#  locatable_id   :integer(4)
#  locatable_type :string(255)
#  created_at     :datetime        not null
#  updated_at     :datetime        not null
#
