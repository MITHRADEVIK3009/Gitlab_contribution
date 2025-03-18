---
stage: Plan
group: Project Management
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
title: Bulk Operations API
---

{{< details >}}

- Tier: Free, Premium, Ultimate
- Offering: GitLab.com, GitLab Self-Managed, GitLab Dedicated

{{< /details >}}

The Bulk Operations API allows you to retrieve information about bulk operations, such as bulk note creation.

## Get bulk operation details

Get details of a bulk operation by its UUID.

```plaintext
GET /bulk_operations/:uuid
```

| Attribute | Type | Required | Description |
| --------- | ---- | -------- | ----------- |
| `uuid` | string | yes | The UUID of the bulk operation |

Example request:

```shell
curl --header "PRIVATE-TOKEN: <your_access_token>" "https://gitlab.example.com/api/v4/bulk_operations/8b8a82b7-e9be-5c96-b7b9-af42f0d541f9"
```

Example response:

```json
{
  "uuid": "8b8a82b7-e9be-5c96-b7b9-af42f0d541f9",
  "operation_type": "create",
  "target_resource": "notes",
  "status": "completed",
  "created_at": "2023-05-15T12:34:56.789Z",
  "updated_at": "2023-05-15T12:35:01.234Z",
  "notes_count": 5
}
```

This endpoint can only be accessed by:

- The user who has created the bulk operation.
- Administrators.
