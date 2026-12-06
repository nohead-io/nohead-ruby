# frozen_string_literal: true

module Nohead
  module Resources
    # The project's activity log, newest first. Needs the audit:read scope.
    class AuditEvents < Resource
      # `filter` takes `type` (exact, or a "record.*" prefix), `resource_type`
      # (a type, or an Array of them), `resource_id`, `actor_type`, `actor_id`
      # and a `created_at` range:
      #
      #   audit_events.list(filter: { type: "record.*", resource_type: %w[record draft],
      #                               created_at: { gte: Time.utc(2026, 10, 1) } })
      #
      # `sort` is "-created_at" (the default) or "created_at".
      def list(filter: nil, sort: nil, limit: nil, cursor: nil)
        filter = filter&.transform_keys(&:to_sym)
        filter[:resource_type] = one_or_in(filter[:resource_type]) if filter&.key?(:resource_type)
        @client.paginate("audit_events_list",
                         query: { filter: filter, sort: sort, limit: limit, cursor: cursor })
      end
    end

    # The projects a connection covers. Needs a connection's access token: an
    # API key has one project, and the API refuses it.
    class Projects < Resource
      # `organization_id` lists one organization's; `deleted: true` lists
      # deleted projects instead (restorable until their purge_after).
      def list(organization_id: nil, deleted: nil, limit: nil, cursor: nil)
        @client.paginate("projects_list",
                         query: { filter: { organization_id: organization_id, deleted: deleted },
                                  limit: limit, cursor: cursor })
      end
    end

    # The organizations of the projects a connection covers, each with the
    # person's role and the permissions it gives. Needs a connection's access
    # token: an API key has one project, and the API refuses it.
    class Organizations < Resource
      # `deleted: true` lists deleted organizations instead (restorable until
      # their purge_after).
      def list(deleted: nil, limit: nil, cursor: nil)
        @client.paginate("organizations_list",
                         query: { filter: { deleted: deleted }, limit: limit, cursor: cursor })
      end
    end

    # Feature flags evaluated for the key's project.
    class FeatureFlags < Resource
      # Flags evaluated for the key's project.
      def list
        @client.request("feature_flags_list")
      end
    end

    # The credentials the client uses.
    class Me < Resource
      # The caller: an API key, with its project, scopes, published_only and
      # expiry, or the person a connection's token acts for.
      def get
        @client.request("me_get")
      end
    end

    # Whether the API is up.
    class Health < Resource
      def check
        @client.request("health_check")
      end
    end
  end
end
