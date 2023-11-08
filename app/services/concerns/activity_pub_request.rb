# frozen_string_literal: true

module ActivityPubRequest
  def upload_activity(payload, inbox_url)
    body = Gitlab::Json::LimitedEncoder.encode(payload, limit: 1.megabyte)

    begin
      Gitlab::HTTP.post(inbox_url, body: body, headers: activity_pub_headers)
    rescue StandardError => e
      raise ActivityPub::ThirdPartyError, e.message
    end
  end

  def activity_pub_headers
    {
      'User-Agent' => "GitLab/#{Gitlab::VERSION}",
      'Content-Type' => 'application/ld+json; profile="https://www.w3.org/ns/activitystreams"',
      'Accept' => 'application/ld+json; profile="https://www.w3.org/ns/activitystreams"'
    }
  end
end
