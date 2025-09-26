
require 'sophia_import.rb'

FileHandling::FileProcessingAfterUpload.async = true


base_email = 'sopira@gmail.com'
# base_email = 'yuri.leikind@profy.be'

password = 'qazqaz'

SophiaImport.cleanup!

libraries = SophiaImport.create_libraries %w(Microsoft MSFT Apple AAPL BMW BMW Nokia NOK)

admin = SophiaImport.create_admin_user 'Michael Sopira', base_email, password, libraries, [[0..1, :admin], [2..-1, :editor]]

super_admin = SophiaImport.create_superadmin 'Albert Einstein', 'sopira+sa@gmail.com', password

SophiaImport.create_fake_groups libraries, 50

SophiaImport.create_fake_projects libraries, 100

SophiaImport.create_fake_doc_types libraries, 100

SophiaImport.create_fake_contacts libraries, 500

SophiaImport.create_fake_users 100, libraries, password, base_email, admin

SophiaImport.setup_fake_auto_sharing admin, super_admin

Library.all.each do |library|
  SophiaImport.create_fake_docs_for_library(2, library)
end

