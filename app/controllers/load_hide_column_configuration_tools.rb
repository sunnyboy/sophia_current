# encoding: utf-8
# There is:
# *            User HideColumnConfiguration
# *      SavedQuery HideColumnConfiguration
# * SavedQueryShare HideColumnConfiguration
#
# SavedQueryShare HCC inherits from SavedQuery HCC
# SavedQuery HCC inherits from User HCC
# User HCC inherits from the defaults in HideColumnConfiguration::HIDDEN_BY_DEFAULT

module LoadHideColumnConfigurationTools
  class << self
    def load_hide_column_configuration(current_user, current_library, params, sq = nil)
      hcc = if sq
        if sq.owned_by?(current_user) # SAVED QUERY SCOPE
          load_hide_column_configuration_for_saved_query(sq, current_library, current_user)

        else # SAVED QUERY SHARE SCOPE
          sq_share = sq.share_for(current_user)

          load_hide_column_configuration_for_saved_query_share(sq, sq_share, current_library, current_user)

        end
      else  # USER SCOPE

        load_hide_column_configuration_for_user(current_user, current_library)
      end

      [hcc, init_deco(hcc, params)]
    end

    def new_hcc(configurable, library)
      HideColumnConfiguration.new(
        column_configurable: configurable,
        library: library
      )
    end

    def init_deco(hcc, params)
      ColumnVisibilityConfigurationDecorator.new(params, hcc)
    end

    def reset_sq_share_visibility_to_sq_visibility!(sq, user)
      return if sq.owned_by?(user)

      if (sq_hcc = sq.hide_column_configuration) &&
         (sq_share = sq.share_for(user)) &&
         sq_share_hcc = sq_share.hide_column_configuration

        unless sq_hcc.equal_settings_to?(sq_share_hcc)
          copy_visibility(sq_hcc, sq_share_hcc)
          sq_share_hcc.save
        end
      end
    end

    def load_hide_column_configuration_for_user_and_its_decorator(current_user, current_library, params)
      hcc = load_hide_column_configuration_for_user(current_user, current_library)
      init_deco(hcc, params)
    end

    private

    def load_hide_column_configuration_for_user(current_user, current_library)
      hcc = find_existing_hcc_for_user current_user, current_library
      if hcc.nil?
        hcc = new_hcc(current_user, current_library) # this is not saved yet, saved on changes only
        set_default_visibility(hcc)
      end
      hcc
    end

    def load_hide_column_configuration_for_saved_query(sq, current_library, current_user)
      hcc = sq.hide_column_configuration

      if hcc.nil?
        hcc = new_hcc(sq, current_library)

        user_hcc = load_hide_column_configuration_for_user(current_user, current_library)

        copy_visibility user_hcc, hcc

        hcc.save # SQ scope hcc's are saved
      end

      hcc
    end

    def load_hide_column_configuration_for_saved_query_share(sq, sq_share, current_library, _current_user)
      hcc = sq_share.hide_column_configuration

      if hcc.nil?
        hcc = new_hcc(sq_share, current_library)

        sq_hcc = sq.hide_column_configuration

        if sq_hcc
          copy_visibility sq_hcc, hcc
        else
          set_default_visibility(hcc)
        end
        hcc.save

      end

      hcc
    end

    def find_existing_hcc_for_user(user, current_library)
      HideColumnConfiguration
        .where(library_id: current_library.id)
        .where(column_configurable_id: user.id, column_configurable_type: 'User').first
    end

    def set_default_visibility(hcc)
      HideColumnConfiguration::HIDDEN_BY_DEFAULT.each do |k, v|
        hcc.send("#{k}=", v)
      end
    end

    def copy_visibility(from_hcc, to_hcc)
      HideColumnConfiguration::FIELDS.each do |k|
        to_hcc.send("#{k}=", from_hcc.send(k))
      end
    end
  end
end
