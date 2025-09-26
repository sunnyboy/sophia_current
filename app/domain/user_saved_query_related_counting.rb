module UserSavedQueryRelatedCounting
  # counting

  def number_of_own_saved_queries_for_library(library)
    own_queries.of_library(library).count
  end

  def number_of_authored_query_shares_for_library(library)
    authored_shares.of_library(library).count
  end

  def number_of_received_query_shares_for_library(library)
    received_saved_query_shares.of_library(library).count
  end

  # maximum

  def maximum_number_of_own_saved_queries_for_library(library)
    maximum_number_of_xxx library, Role::MAXIMAL_NUMBER_OF_OWN_QUERIES
  end

  def maximum_number_of_authored_query_shares_for_library(library)
    maximum_number_of_xxx library, Role::MAXIMAL_NUMBER_OF_AUTHORED_QUERY_SHARES
  end

  def maximum_number_of_received_query_shares_for_library(library)
    maximum_number_of_xxx library, Role::MAXIMAL_NUMBER_OF_RECEIVED_QUERY_SHARES
  end

  def maximum_number_of_xxx(library, what)
    _role = ad_hoc? ? role_for(library) : :ad_hoc
    what[Employment::ROLES_REVERSED[_role]]
  end

  # exceeds?

  def maximum_number_of_own_saved_queries_for_library_reached?(library)
    max = maximum_number_of_own_saved_queries_for_library(library)
    number_of_own_saved_queries_for_library(library) >= max ? max : false
  end

  def maximum_number_of_authored_query_shares_for_library_reached?(library)
    max = maximum_number_of_authored_query_shares_for_library(library)
    number_of_authored_query_shares_for_library(library) >= max ? max : false
  end

  def maximum_number_of_received_query_shares_for_library_reached?(library)
    max = maximum_number_of_received_query_shares_for_library(library)
    number_of_received_query_shares_for_library(library) >= max ? max : false
  end
end
