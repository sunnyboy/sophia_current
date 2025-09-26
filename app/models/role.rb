# encoding: utf-8
module Role
  MAXIMAL_NUMBER_OF_OWN_QUERIES = {
    super_admin:  100_000,
    admin:        1000,
    collaborator: 1000,
    author:       500,
    editor:       100,
    reader:       100,
    ad_hoc:       100
  }

  MAXIMAL_NUMBER_OF_AUTHORED_QUERY_SHARES = {
    super_admin:  100_000,
    admin:        1000,
    collaborator: 1000,
    author:       500,
    editor:       100,
    reader:       100,
    ad_hoc:       100
  }

  MAXIMAL_NUMBER_OF_RECEIVED_QUERY_SHARES = {
    super_admin:  100_000,
    admin:        1000,
    collaborator: 1000,
    author:       500,
    editor:       100,
    reader:       100,
    ad_hoc:       100
  }
end
