# encoding: utf-8
class DocMovesController < ApplicationController
  before_filter :authenticate_user!

  include DocBulkActionsMixin

  def update
    authorize! :move_docs, DocumentBase

    move = params[:copying_or_moving] == 'move'

    if params[:library_id] &&
       (target_library = Library.where(id: params[:library_id]).first)

      bulk_action do |docs|
        copy_task = Copying.save(@current_library, target_library, @current_user, move, docs)

        if copy_task.ok_to_perform_synchronously?
          Copying.copy copy_task

          notice = move ? 'documents.moved' : 'documents.copied'
          flash[:notice] = notice._(count: docs.size, library: target_library.name)

        else

          CopyWorker.perform_async copy_task.id

          notice = move ? 'documents.will_be_moved' : 'documents.will_be_copied'
          flash[:notice] = notice._(count: docs.size, library: target_library.name)
        end
      end

    end

    render json: { reload: true }
  end
end
