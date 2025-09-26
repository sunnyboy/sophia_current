# encoding: utf-8
module SavedQuery::SqInitMixin
  protected

  def init_saved_query
    @sq = SavedQuery.find(params[:saved_query_id])
  end
end
