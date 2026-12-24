# Notification

A Rails API-only app with live like notifications. When someone likes your post, your unread badge updates over a WebSocket.

## Ruby version

Ruby 4.0.10, Rails 8.1

## System dependencies

- Bundler
- The database set in `config/database.yml`
- Gems: `jwt`, `bcrypt`

## Configuration

- `config/cable.yml`: `async` in development, `solid_cable` in production.
- `config/environments/development.rb`: `config.action_cable.disable_request_forgery_protection = true`
- JWTs are signed with `secret_key_base` and last 1 hour.

## Database creation

```bash
bundle install
bin/rails db:create
```

## Database initialization

```bash
bin/rails db:migrate
bin/rails runner 'owner = User.create!(email: "owner@example.com", password: "secret123"); User.create!(email: "fan@example.com", password: "secret123"); puts owner.posts.create!(title: "Hello").id'
```

The last command prints the test post's id.

## How to run the test suite

```bash
bin/rails test
```

No notification tests have been written yet.

To test by hand, start `bin/rails server`, open `http://localhost:3000/badge.html`, then like the post as the fan (use your post id):

```bash
FAN_TOKEN=$(curl -s -X POST http://localhost:3000/login \
  -H "Content-Type: application/json" \
  -d '{"email":"fan@example.com","password":"secret123"}' \
  | ruby -rjson -e 'puts JSON.parse(STDIN.read)["token"]')

curl -i -X POST http://localhost:3000/posts/1/like -H "Authorization: Bearer $FAN_TOKEN"
```

## Services (job queues, cache servers, search engines, etc.)

Action Cable handles the WebSocket at `/cable?token=<token>`, using `NotificationsChannel`. The notification code needs no job queue or search engine.

## Deployment instructions

- Delete `public/badge.html`, which contains a test password.
- Set up the Solid Cable database with `bin/rails db:prepare`.
- Set `config.action_cable.allowed_request_origins`.
- Use HTTPS and `wss://`, rate-limit `/login` and keep tokens out of logs.

## API

All endpoints except `/login` need `Authorization: Bearer <token>`.

| Method | Path | Purpose |
|---|---|---|
| POST | `/login` | get a token with `email` and `password` |
| POST | `/posts/:post_id/like` | like a post |
| DELETE | `/posts/:post_id/like` | unlike a post |
| GET | `/notifications` | unread count and latest 30 |
| POST | `/notifications/read_all` | mark all as read |

The notification model is `UserNotification`, because the app's module is already named `Notification`.