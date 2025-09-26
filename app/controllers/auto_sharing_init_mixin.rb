# encoding: utf-8
module AutoSharingInitMixin
  def init_autoshare_assignment_lists_for_employments
    if @current_library

      @share_to_employments = @current_employment.share_to_employments.no_ad_hoc

      @all_employments_of_current_library = @current_library.employments.no_ad_hoc.reject { |empl| empl == @current_employment }

      @all_employments_of_current_library -= @share_to_employments

      @select_size = [[@all_employments_of_current_library.size, @share_to_employments.size].max, 11].min

    else
      @all_employments_of_current_library = @share_to_employments = []
    end
  end

  def init_autoshare_assignment_lists_for_groups
    if @current_library

      @share_to_groups = @current_employment.share_to_groups

      @all_groups_of_current_library = @current_library.groups - @share_to_groups

      @select_size_groups = [[@all_groups_of_current_library.size, @all_groups_of_current_library.size].max, 11].min

    else
      @all_groups_of_current_library = @all_groups_of_current_library = []
    end
  end
end
