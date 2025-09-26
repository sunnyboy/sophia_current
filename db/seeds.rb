require 'sophia_import.rb'

FileHandling::FileProcessingAfterUpload.async = true

password = 'qazqaz'

SophiaImport.cleanup!
libraries = SophiaImport.create_libraries %w(Domicilis DOM Wedding WED MM-MM MM-MM Monika_Foto MOFOTO Testbed TB)

admin1 = SophiaImport.create_admin_user 'Michael', 'sopira@gmail.com', password, libraries, [[0..-2, :admin], [-1..-1, :editor]]
admin2 = SophiaImport.create_admin_user 'Yuri Leikind', 'yuri.leikind@profy.be', password, libraries, [[0..-2, :admin], [-1..-1, :editor]]

super_admin = SophiaImport.create_superadmin 'Michael Sopira', 'sopira@me.com', password

domicilis = libraries.detect{|l| l.name == 'Domicilis'}


Project.relaxed_mode = true
SophiaImport.each_project_to_import do |legacy_id, code, name, note|
  name = code if name.blank?
  print 'creating project: '
  print [code, name, note].inspect
  puts
  domicilis.projects.create!(name: name, note: note, code: code, legacy_id: legacy_id)
end

Category.relaxed_mode = true
SophiaImport.each_category_to_import do |_, code, name, note|
  print 'creating category: '
  print [code, name, note].inspect
  puts
  domicilis.categories.create!(name: name, note: note, code: code)
end

Project.relaxed_mode = true
SophiaImport.each_contact_to_import do |legacy_id, company_name, first_name, last_name, title|
  unless [company_name, first_name, last_name].all?(&:blank?)
    print 'creating contact: '
    print [company_name, first_name, last_name, title].inspect
    puts
    domicilis.contacts.create!(
      first_name: first_name,
      last_name: last_name,
      title: title,
      company_name: company_name,
      legacy_id: legacy_id
    )
  end
end

SophiaImport.create_fake_users 20, [libraries[0]], 'qazqaz', 'yuri.leikind@profy.be', admin2

SophiaImport.create_fake_docs_for_library 300, libraries[0]
