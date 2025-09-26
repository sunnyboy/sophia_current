# encoding: utf-8
# Action
# Subject
#    subject_type
#    subject_id
#    subject_type_copy
#    subject_description
# Object
#    object_type
#    object_id
#    object_type_copy
#    object_description
# Recipient
#    recipient_type
#    recipient_id
#    recipient_type_copy
#    recipient_description
# Cause
#    cause_type
#    cause_id
#    cause_type_copy
#    cause_description

class Event < ActiveRecord::Base
  attr_accessible :action, :library, :library_name, :subject, :_object, :recipient, :cause, :created_at

  validates_presence_of :action

  belongs_to :library, class_name: 'Library'

  belongs_to :subject,    polymorphic: true
  belongs_to :_object,    polymorphic: true
  belongs_to :recipient,  polymorphic: true
  belongs_to :cause,      polymorphic: true

  class << self
    def register(library, action, opts = {})
      event = self.new(
        action:        action,
        library:       library,
        library_name:  library ? library.name : nil,
        subject:       opts[:subject],
        _object:       opts[:_object],
        recipient:     opts[:recipient],
        cause:         opts[:cause],
        created_at:    opts[:created_at]
      )

      [:subject, :_object, :recipient, :cause].each do |field|
        if obj = event.send(field)
          event.send "#{field}_type_copy=",   obj.class.to_s
          event.send "#{field}_description=", obj.inspect_for_event
        end
      end
      event.save
      event
    end
  end
end

# == Schema Information
#
# Table name: events
#
#  id                    :integer          not null, primary key
#  created_at            :datetime
#  action                :string(255)
#  library_id            :integer
#  library_name          :string(255)
#  subject_type          :string(255)
#  subject_id            :integer
#  subject_type_copy     :string(255)
#  subject_description   :string(255)
#  _object_type          :string(255)
#  _object_id            :integer
#  _object_type_copy     :string(255)
#  _object_description   :string(255)
#  recipient_type        :string(255)
#  recipient_id          :integer
#  recipient_type_copy   :string(255)
#  recipient_description :string(255)
#  cause_type            :string(255)
#  cause_id              :integer
#  cause_type_copy       :string(255)
#  cause_description     :string(255)
#
