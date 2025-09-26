class SetDeletionRequestsFields < ActiveRecord::Migration
  def up
    execute %`
      update documents
      inner join deletion_requests on
      (
        deletion_requests.document_id = documents.id
        and (caused_by_move is false or caused_by_move is null))
      set explicit_deletion_request_present = 1;
    `

    execute %`
      update documents
      inner join deletion_requests on
      (deletion_requests.document_id = documents.id and caused_by_move is true)
      set move_deletion_request_present = 1;
    `
  end

  def down
  end
end
