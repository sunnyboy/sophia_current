class StatisticsCalculator
  SQL1 = %!
    select
    vat,
    project_id,
    sum(amount) as brutto,
    sum(netto) as netto
    from `document_amounts`
    where `document_amounts`.`document_id` in (!

  SQL2 = ') group by concat(vat, `project_id`) '

  attr_reader :all_paid, :amount_without_projects_present

  def initialize(grid_state)
    @project_ids = Set.new
    @vats        = Set.new

    @table_by_projects_and_vats = {}

    @netto_sum_per_project  = {}
    @brutto_sum_per_project = {}
    @netto_sum_per_vat      = {}

    StatisticsCalculator.each_record(grid_state) do |vat, project_id, amount, netto|
      @project_ids << project_id
      @vats        << vat

      @table_by_projects_and_vats[vat] = {} unless @table_by_projects_and_vats.key?(vat)
      @table_by_projects_and_vats[vat][project_id] = [amount, netto]

      @amount_without_projects_present = true if project_id.nil?

      @netto_sum_per_project[project_id] = 0 unless @netto_sum_per_project.key?(project_id)
      @netto_sum_per_project[project_id] += netto

      @brutto_sum_per_project[project_id] = 0 unless @brutto_sum_per_project.key?(project_id)
      @brutto_sum_per_project[project_id] += amount

      @netto_sum_per_vat[vat] = 0 unless @netto_sum_per_vat.key?(vat)
      @netto_sum_per_vat[vat] += netto
    end

    @ordered_vats = @vats.to_a.sort

    @ordered_projects = Project.where(['id in (?)', @project_ids]).sort_by(&:code_and_name)
    @vats.to_a.sort

    @all_paid = grid_state.ids.blank? ? 0 :
      Payment.where(['payments.document_id in (?)', grid_state.ids]).sum(:amount)
  end

  def netto_sum_for_project(project_id)
    @netto_sum_per_project[project_id]
  end

  def brutto_sum_for_project(project_id)
    @brutto_sum_per_project[project_id]
  end

  def total_netto
    @netto_sum_per_project.values.sum
  end

  def total_brutto
    @brutto_sum_per_project.values.sum
  end

  def netto_sum_for_vat(vat)
    @netto_sum_per_vat[vat]
  end

  def brutto_for(vat, project_id)
    some_value_for(vat, project_id, 0)
  end

  def netto_for(vat, project_id)
    some_value_for(vat, project_id, 1)
  end

  def some_value_for(vat, project_id, which)
    if @table_by_projects_and_vats[vat] && @table_by_projects_and_vats[vat][project_id]
      @table_by_projects_and_vats[vat][project_id][which]
    end
  end

  def each_vat
    @ordered_vats.each{|vat| yield vat}
  end

  def vat_count
    @ordered_vats.size
  end

  def each_project
    @ordered_projects.each{|project| yield project}
  end

  def self.each_record(grid_state)
    return if grid_state.ids.blank?

    sql = SQL1 + grid_state.ids.join(', ') + SQL2

    res = grid_state.class.connection.execute sql

    res.each do |row|
      vat        = row[0].to_i
      project_id = row[1].nil? ? nil : row[1].to_i
      amount     = row[2].to_f
      netto      = row[3].to_f

      yield vat, project_id, amount, netto
    end
  end
end
