# Changelog

Changes to the `nohead` gem that you can notice. Versions follow
[Semantic Versioning](https://semver.org): additive API changes are minor
releases; a change that could break your code is a major one. Each release's
section is its GitHub release's notes.

## 0.34.0

- Videos have a length. An asset's `duration_ms` is its video's, in
  milliseconds, and `has_audio` says whether it has an audio track. Both are
  read after the upload, so they are `nil` for a few seconds, and stay `nil`
  for a video whose length can't be read.
- Public search hits can return a video's length: an asset field's `returned`
  parts can name `duration_ms`.

## 0.33.0

- **Breaking:** `api_key: ""`, as from an empty variable, raises. It used to
  fall back to `NOHEAD_API_KEY`, which may be another project's key. `nil` or
  left out, it still defaults to `NOHEAD_API_KEY`.
- `records.get_schedule` returns an empty schedule, both times `nil`, for a
  record with none. It used to raise `NotFoundError`.
- `assets.list` lists uploaded files only, no longer uploads that are
  unfinished or failed. `assets.get` still finds those.

## 0.32.0

- Videos have a poster. An asset's `poster_url` is a frame of its video, for a
  `<video>`'s `poster`, and takes the options an `image_url` does:
  `Nohead::Images.url(asset.poster_url, width: 800)`. It is made after the
  upload, so it is `nil` for a few seconds, and stays `nil` for a video over
  10 minutes or one that can't be read. With it come the video's
  `preview_url`, `width` and `height`.
- Rich text shows videos, as `video` nodes beside `image` ones; `expand:`
  embeds their assets too.

## 0.31.0

No changes in this SDK: the SDKs keep one version, and this release makes the
TypeScript SDK work in React Native apps.

## 0.30.0

- `Nohead::Images.url` given a URL that already has options, such as one it
  made, puts the new options in place of all of them. It used to add them
  beside the old ones, so `Nohead::Images.url(made, width: 400)` kept
  `made`'s other options (its quality or `dpr`, say) and made a different
  image. A format the URL names still stays unless `format:` is given.
- Audit events' `resource` carries `title`: for a record's events and its
  drafts', the record's title as it is now; null for other resources, and
  without `records:read`.

## 0.29.0

- `api_key:` takes a callable that returns the key, called before each
  request: a connection's client keeps working as its OAuth library refreshes
  the access token. What the callable raises, the call raises.

- Records carry `editor_url`, their page in the web editor, as drafts do.

## 0.28.0

- `projects.list` and `organizations.list` list the projects a connection
  covers and their organizations, each with what the person's role allows.
  They take a connection's access token, passed as `api_key:`: an API key has
  one project, and the API refuses them.

- A client given a `project_id:` names it in each request (`Nohead-Project`),
  so a connection's client works in that project and finds its collections by
  slug. An API key's requests carry it too, and the API ignores it there.

## 0.27.0

- `rich_text:` takes `"text"`: rich text as plain text, without markup or
  images, for excerpts, descriptions and previews. Each block, list item and
  table cell is on a line of its own.

## 0.26.0

- `expand` takes a dotted key, which reaches one relation further:
  `author.photo` embeds the author, and the author's photo under the
  author's own `expanded`. It counts the author toward the five fields.

## 0.25.0

- A field's search options are its configuration's `search` hash, as the
  API now has them: `searchable`, `filterable`, `sortable` and `returned`,
  where a relation's `searchable` and an asset's or relation's `returned`
  take a list (related field IDs, or an asset's parts) in place of `true`.
  The gem passes configurations through as they are, so code that sets
  the old `searchable`, `filterable`, `sortable`, `included`, `expanded`
  or `searched` options needs the new shape. Search-only related fields
  filter and facet under `expanded.<key>.unreturned.<field>`.

## 0.24.0

- A `base_url` with an IPv6 address (`http://[::1]:3000`) connects; it
  failed to resolve the bracketed address.
- `assets.upload` sends at most `byte_size` bytes of a file, and raises
  `UploadError` when the file has fewer; it sent every byte the file had.
  A path or an open file that isn't a regular file, such as a named pipe
  or `/dev/stdin`, needs `byte_size`, as a stream does: its size on disk
  isn't what it holds.
- The path of a directory raises `Errno::EISDIR` before an upload starts,
  rather than `ConnectionError` once it had.
- A `transport:` of your own gets an upload's body as an object that reads
  as an IO does (`read`, `readpartial` and `size`) and stops at
  `byte_size`, rather than the file itself.
- An empty `idempotency_key` for `assets.upload` counts as not given, as it
  does for every other method.
- `Webhooks.unwrap` says a `webhook-timestamp` that isn't digits is not a
  number, rather than too far from the current time, as the other SDKs do.

## 0.23.0

- A webhook's `failing_since` and `last_succeeded_at` (its health) are
  read as `Time`, like its other timestamps.

## 0.22.0

- `ValidationError#field_errors`: the first message for each field, by its
  key (`{ "email" => "is required" }`), to show beside a form's fields.
  Details without a field are left out; `details` keeps every code.

## 0.21.0

- Nothing changed in the gem: the SDKs share one version, and this release
  matches the TypeScript SDK's 0.21.0, whose public search changed.

## 0.20.0

- Nothing changed in the gem: the SDKs share one version, and this release
  matches the TypeScript SDK's 0.20.0, whose reads changed.

## 0.19.0

- **Breaking:** `Nohead::Images.url` refuses a processing option image URLs
  don't take, naming it, instead of building a URL that answers 404: imgproxy
  Pro's options, such as `sa`, `mc` or `co`, and presets other than
  `pr:preview`. The ones image URLs take are listed in the images guide.
- Uploads send a content type only when one is given; without it, the API
  types the file by its filename, the same for every client and from a far
  wider list than the SDKs knew (a `.mov` is `video/quicktime` and gets a
  `media_url`). The SDKs' own extension table is gone.

## 0.18.0

No changes in this SDK: the SDKs keep one version, and this release moves the
TypeScript SDK's Astro loader and image service to a package of their own,
`@nohead/astro`.

## 0.17.0

No changes in this SDK: the SDKs keep one version, and this release adds the
TypeScript SDK's Astro loader option `references`, naming the Astro collection a
related collection is loaded as.

## 0.16.0

No changes in this SDK: the SDKs keep one version, and this release gives the
TypeScript SDK's Astro loader entries their record's `published_at`, `created_at`
and `updated_at`.

## 0.15.1

No changes in this SDK: the SDKs keep one version, and this release stops the
TypeScript SDK's Astro image service from making an image's fallback `src` at
the original's full size.

## 0.15.0

- The client reads `NOHEAD_API_URL` as its default `base_url:`, as the CLI
  does, so one environment points both at the same API (before, a script
  sent its key to `https://api.nohead.io` whatever the CLI used). An explicit
  `base_url:` still wins.
- `records.create` takes `publish: true`: the record is created published in
  one request (with `upsert_on:`, a record already published stays so).
- `assets.upload` and `assets.create_upload` take `alt:`, the asset's alt
  text from the start, so no `assets.update` follows each upload.
- `me.get`'s `api_key` has `collections`: for a key with `schema:write`,
  its organization's active collections across all its projects and the
  plan's limit (`nil` when unlimited), so a script can check new
  collections fit before creating any; `nil` for other keys.

## 0.14.0

No changes in this SDK: the SDKs keep one version, and this release gives
the TypeScript SDK's Astro loader its schema and types, and its image
service defaults from astro.config.

## 0.13.0

No changes in this SDK: the SDKs keep one version, and this release adds
Astro support and image-loader fixes to the TypeScript SDK.

## 0.12.0

- `webhooks.create` and `webhooks.update` take `published_only:`, and every
  webhook has `"published_only"`: a published-only webhook sends only the events that change
  what a published-only API key reads (a record published, unpublished or
  edited while live, schema changes, changes to assets that published records
  use), and skips drafts, schedules and edits to unpublished records.
- Audit events have `note`: the change note (`Nohead-Change-Note`) a record
  or schema change was made with, or `null`.

## 0.11.0

- `records.diff` takes `rich_text:`, and the client's `rich_text:` now applies
  to it: a rich text field's `before` and `after` read as HTML or Markdown
  instead of documents. A revert preview's `changes` follow `rich_text:` too.

## 0.10.0

- Rich text fields read as HTML or Markdown with `rich_text:` (`"document"`,
  the default, `"html"` or `"markdown"`), on `Nohead::Client.new` and
  `with_options` for every call, or on a call: the methods that return
  records or drafts take it, and a call's value wins over the client's. The
  field's value is then a string, in records embedded with `expand:` too.
  Writing Markdown already worked: `data` is sent as it is.

## 0.9.0

- **Breaking:** the client no longer reads `NOHEAD_API_URL`: a stray value
  sent requests, with the API key, to another host. The base URL is
  `base_url:`, else `https://api.nohead.io`; pass `base_url:` to use another
  API, as in `Nohead::Client.new(base_url: ENV.fetch("NOHEAD_API_URL"))`.
- A request is sent once per attempt. Net::HTTP retried a GET, PUT or DELETE
  that timed out or lost its connection once more on its own, so a stalled
  request waited twice the `timeout:`, `max_retries:` sent more attempts than
  asked (unseen by `on_retry:`), and a stalled upload was sent again with its
  stream already read.
- `Images.url` writes the same URL as the other SDKs for the same image and
  options: a whole-number Float is written as an integer (`dpr: 2.0` is
  `dpr:2`, not `dpr:2.0`), and `dpr: 0` or `quality: 0` is left out rather
  than written as `dpr:0` or `q:0`.
- Deprecation and plan-usage warnings are given once per process, as in the
  other SDKs, rather than once per client: an app that builds a client per
  request no longer repeats them on every request.
- `assets.upload` of a stream that cannot seek, such as a pipe or `$stdin`,
  with `byte_size:` no longer raises `Errno::ESPIPE`. Its bytes are sent
  once: a storage error is not retried, since they can't be read again.
- `Webhooks.unwrap` reads headers, body and secret as bytes. A non-ASCII
  `webhook-id` with a binary body (as Rack passes it) no longer raises
  `Encoding::CompatibilityError`, a secret in another encoding raises
  `WebhookVerificationError`, and a header that is not valid UTF-8 is refused
  for its signature or timestamp, not as "The webhook secret is not base64".
- `Webhooks.unwrap` refuses an unset or empty secret with
  `WebhookVerificationError` ("The webhook secret is empty"), instead of
  `NoMethodError` or a signature mismatch, and verifies a repeated
  `webhook-signature` header given as an Array.
- A path value of `"."` or `".."` (an ID such as `records.get(".")`) raises
  `Nohead::Error` (`Invalid record_id: "."`) before anything is sent, as
  `nil` or `""` does, instead of reaching a URL that a proxy could resolve to
  another path.
- An empty string is the same as leaving an option out, as in the other
  SDKs: `project_id: ""` looks the project up, `idempotency_key: ""`
  generates a key (it was sent empty) and `change_note: ""` sends no
  `Nohead-Change-Note` header.
- `base_url:` loses every trailing slash (it lost one), and a base URL that
  isn't `http` or `https` raises `Nohead::Error` ("base_url must be an http or
  https URL") when the client is built, instead of `NoMethodError` at the
  first request.
- Headers are sent once per name, whatever its case: the client's
  `headers:` replace the SDK's own, and the ones request options set
  (`Content-Type`, `Idempotency-Key`, `If-Match`, `Nohead-Change-Note`)
  replace both. A custom `transport:` used to get both spellings.
- `if_match:` takes a Hash with a revision (`{ revision: 3 }`) as well as a
  revision number or a record or draft; anything else, such as `"3"`, raises
  `ArgumentError` (a Hash or String was sent as it was written).
- The project lookup (`GET /v1/me`, without `project_id:`) runs once when
  several threads need it at the same time.
- `search` with both `collections:` and a `collection` filter searches
  `collections:`, as the other SDKs do (the filter won).
- `APIError#api_message` is the API's own message, without the status, type
  and request ID that `message` adds.
- A redirect is an `APIError` whose message says to check the base URL
  (`301 redirect: The API answered with a redirect to <Location>; check the
  base URL`), instead of "Request failed with status 301".
- A malformed response (a broken status line or header,
  `Net::HTTPBadResponse`, `Net::HTTPHeaderSyntaxError`, `Net::ProtocolError`,
  or a broken compressed body) is a `ConnectionError`, retried like a
  dropped connection, instead of escaping as Net::HTTP's own error.
- A list call whose response isn't a page raises `Nohead::Error` ("The API's
  response could not be read (HTTP 200)") instead of `KeyError` or
  `NoMethodError`.
- `Retry-After` is read with spaces around it (`" 5"`); anything but whole or
  decimal seconds or an HTTP date is ignored, as before.
- Error details that aren't objects are kept, with the code `"unknown"` and
  the value as their message, instead of left out.
- An empty `Deprecation` header no longer warns.
- `on_retry:`, a client option, is called before each retry's wait (of
  uploads' bytes too) with a `Nohead::RetryEvent`: the attempt, the delay in
  seconds, the URL, and the status or error that failed, as the other SDKs'
  retry callbacks are.
- `with_options(timeout:, max_retries:, headers:, on_retry:)` returns a copy
  of the client with other settings, sharing its project lookup.
- `timeout:` is documented as what it is: the longest wait without progress
  (connecting, waiting for the response, between reads and writes of a
  body), not a limit on the whole attempt.
- `assets.upload` raises `UploadError` ("Could not upload a.png: <reason>",
  with the `ConnectionError` as its `cause`) when storage can't be reached
  or times out, as it does when storage refuses the bytes, instead of
  `ConnectionError` or `TimeoutError`.
- `assets.upload` with `filename: ""` or `content_type: ""` uses the
  defaults (the file's name, else `upload`; the extension's type, else
  `application/octet-stream`) instead of sending them empty.
- `Images.url` leaves out options given as `""` (`gravity: ""`,
  `format: ""`...) instead of writing `g:` or a trailing `@`, and `fit: nil`
  (or `""`) means the default `contain` instead of raising `ArgumentError`.

## 0.8.0

- Assets have `file_url`, the file as uploaded, which downloads under its
  filename, and for video and audio `media_url`, which plays it inline (in
  `<video>` and `<audio>`, with range requests). Both are open, never expire
  and are cached on a CDN, like `image_url`.

- `assets.download_url` is removed, with the API's
  `GET /v1/assets/{asset_id}/download-url` and its 2-minute links: use the
  asset's `file_url`.

- An upload larger than the plan allows (10 MB a file on Free, 100 MB on paid
  plans) is refused with a `Nohead::PlanLimitExceededError` when it starts.

## 0.7.0

- `assets.list(q:, kind:)`: `q` finds assets whose filename or alt text has
  every word, ignoring case; `kind` lists only `image`, `video`, `audio`,
  `document` or `other` assets, or several kinds as an array.

## 0.6.0

- API keys now start `nohead_sk_`, or `nohead_pk_` for published-only keys;
  keys in the old `sk_live_` format no longer work. The gem sends whatever key
  it's given, so only the docs and examples change.

- `assets.update(asset, filename:, alt:)` renames an asset and sets its alt
  text (`PATCH /v1/assets/{asset_id}`). Assets have `alt` (a string or
  `nil`), and webhooks can subscribe to `asset.updated`.

- Image URLs are open. Assets have `image_url`, the whole image, and the new
  `Nohead::Images.url` writes any of imgproxy's processing options into it,
  without a request.

- **Breaking:** `assets.image_url` is gone, with the API's
  `GET /v1/assets/{asset_id}/image-url`: use `Nohead::Images.url`, which
  needs no request.

- **Breaking:** collections have no `search_enabled`, and search indexes no
  `enabled`, and collections' `create` and `update` no longer take
  `search_enabled:`: API keys search every collection they can read.

- `revisions.get(revision)` reads a revision by its own `rev_` ID, as
  webhooks and the activity log name it (`GET /v1/revisions/{revision_id}`).

- `records.create` takes `upsert_on:`, a unique field's key: the record
  holding that value is updated instead, if one exists, and `if_match:`
  applies to that update.

- Collections have `public_search`: whether the project's search tokens find
  their published records. Off by default;
  `collections.create(public_search: ...)` and `collections.update` take it. A
  collection's search index has `index`, the name a token searches it by.

## 0.5.0

- **Breaking:** field migrations are created under their collection:
  `migrations.create(collection, field_id:, ..., dry_run: true)`
  (`POST /v1/collections/{collection_id}/migrations`) replaces
  `fields.migrate(field, ...)`. It returns a preview for a dry run, and the
  FieldMigration otherwise.
- **Breaking:** `drafts.list` no longer takes `record_id:`; a record's draft
  is `records.drafts(record)`.
- **Breaking:** `assets.list(content_type:)` takes one MIME type or `type/*`
  wildcard (`"image/*"`), or an Array of them, sent as
  `filter[content_type][in]` (an empty Array is any type). A
  comma-separated string is no longer several types.
- **Breaking:** `audit_events.list` sorts by `created_at` or `-created_at`
  (the default; was `id` and `-id`), and `records.list` no longer sorts by
  `id`.
- Webhook events always carry `actor` and `via`, and `via` is no longer
  `import` or `migration`.

## 0.4.0

- **Breaking:** a field's `api_key` is its `key` (in fields, their aliases,
  `fields.create(..., key:)` and `fields.update(..., key:)`), as the
  editor's "Field key" says. API keys keep their name.
- **Breaking:** `collections.schema_changes.get(schema_change)` takes the
  schema change's ID alone (`GET /v1/schema-changes/{id}`).
- **Breaking:** `fields.update` no longer takes `type` or `multiple`; they
  rewrite record values, so they are `fields.migrate`. The API refuses a
  body key an operation doesn't take with `400` (`unknown_parameter`,
  naming it), so a misspelt keyword no longer passes unnoticed.
- The contract types each field's `configuration` by field type; the API
  reference lists each type's options.

## 0.3.0

- **Upgrade required:** 0.1 and 0.2 no longer work with the current API,
  whose paths changed.
- `change_note` is sent percent-encoded (UTF-8), so change notes work in any
  language: a note outside ASCII used to fail the request.
- Drafts: changes to a record that wait until they are merged into it, now
  or at a set time. `drafts.create`, `list`, `get` (with `expand`, for
  previews), `update`, `discard`, `merge`, `schedule` and `unschedule`, and
  `records.drafts`. `records.publish` on a live record with a pending draft
  raises `ConflictError` (`draft_pending`). Webhook events of `draft.*` carry
  the `draft` and its `draft_id`, and a merge's `record.updated` its
  `draft_id`.
- **Breaking:** the API is resource-oriented. Method names stay; what they
  return and take follows it:
  - Records have no `status`, `schedule` or `deleted`: a record is published
    when `published_at` is set, and has `deleted_at` and `purge_after`.
    Filter with `{ published_at: { exists: true } }`. `records.get` returns
    deleted records too (no `include_deleted`).
  - `records.schedule` replaces the whole schedule: a time left out is
    cleared, and `clear:` is gone. It and `unschedule` return the schedule,
    and `records.get_schedule`, `records.publication` and
    `records.scheduled_changes` are new. A scheduled change has no
    `last_error`. `records.bulk` returns a record batch.
  - `search` takes `filter:` as `records.list` does
    (`filter: { published_at: { exists: true } }`) instead of
    `status: "published"`.
  - `records.diff(record, from:, to:)` and
    `fields.reorder(collection, field_ids:)` take keywords.
  - `audit_events.list` filters by `type` (was `action`), `resource_type`
    (a type, or an Array of them), `resource_id`, `actor_type`, `actor_id`
    and a `created_at` range (`{ gte: ..., lt: ... }`, was `since` and
    `until`); the API refuses other filters. Events have `object: "event"`
    and their name in `type`, and a field's events the resource type
    `field`.
  - `records.revisions.list` filters by a `created_at` range (was `since`
    and `until`), and a revision's `operation` can be `merge` (no
    `import`).
  - Schema changes have no `status`.
  - Collections, fields, assets and webhooks have `deleted_at` and
    `purge_after` instead of `deleted`, and migrations
    `cancel_requested_at`.
  - `assets.create_upload` returns the asset with its `upload`.
  - `fields.reorder` returns the field order; `fields.order` reads it.
  - Webhook event types are the same as the activity log's
    (`record.restored`, `field.updated`, ..., and wildcards such as
    `record.*`), and events carry
    `actor` and `via`. `webhooks.rotate_secret` returns the new webhook
    secret with its value; the old secret signs for 24 hours more.
    `webhooks.secrets.list`, `webhooks.secrets.retire`, `webhooks.restore`
    and `webhooks.list(deleted: true)` are new. There is no
    `record.imported` event; `field.*` events carry the `field_id`, and
    schema events' `collection` its `object`.
  - `if_match` and `change_note` go where the API takes them:
    `records.restore` takes `if_match` and `records.revisions.revert`
    `change_note`. Methods that take fields as keywords
    (`webhooks.create`, `assets.create_upload`...) raise ArgumentError for
    an `if_match` or `change_note` they don't take, instead of sending it
    as a field.
  - Timestamps are the ones the API declares, so `purge_after`, a
    scheduled change's `at` and `health.check`'s `time` are Times too, and
    a record's field values are left as they come (a field whose name
    ended in `_at` used to be a Time).
- **Breaking:** the `datetime` field type is now `date`. A plain date field holds
  `YYYY-MM-DD`; with `include_time` it holds a moment, written in the field's
  `time_zone` when it has one. Field migrations take `time_zone`, the zone
  whose day each moment falls on when the time is removed.
- Boolean fields can't be `required`: a boolean is true or false, and no
  value reads as false.
- Text fields take a `format` (`email`, `url`, `slug`; slugs are always
  unique) and text and integer fields `unique`; a taken value's error detail
  has the `record_id` that has it (`code: "taken"`).
- Filters take operators: `{ price: { lt: 50 } }`, with `eq`, `ne`, `gt`,
  `gte`, `lt`, `lte`, `in` (an array) and `exists`, and record lists sort by
  a field's value. Commas and backslashes in array values are escaped, so a
  value can hold a comma.
- Date filters take `today`, and dates with a time `now`.
- `assets.usage`: where an asset is used, as counts of the records that use
  it (and of those, the published ones) and the 10 most recently updated with
  the fields that use it. Needs the `records:read` scope too.
- `assets.purge`: permanently deletes a deleted asset now, instead of at its
  `purge_after`, and frees its storage.
- `fields.get`.
- `assets.upload` with an `idempotency_key` resumes: an asset that is
  already `ready` comes back without sending the bytes again, and one whose
  upload URL expired raises `UploadError` (start over with a new key).
- An error reads only the fields of the API's error envelope that have the
  right type, so JSON from a proxy or gateway that merely looks like one no
  longer gives it a non-string `message`, `type` or `request_id`, turns a
  `details` object into key-value pairs, or makes `current_revision` raise on
  a detail that isn't an object.

## 0.2.0

- Types follow the API's current contract. They add types only for
  operations an API key can't call, so no method changed.

## 0.1.0

The first release.

- `Nohead::Client`, with methods for every operation an API key can call:
  records (with revisions, scheduling, bulk changes and search),
  collections, fields and migrations, assets, webhooks and their deliveries,
  the audit log, feature flags.
- Results you read with methods or `[]`, pages that are Enumerable across
  every page, timestamps as Times.
- Typed errors per API error type, retries with idempotency keys,
  `if_match` and change notes.
- `assets.upload` in one call (paths or IO), and webhook verification
  (`Nohead::Webhooks.unwrap`). No runtime dependencies.
