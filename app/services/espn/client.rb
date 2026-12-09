require 'net/http'

module Espn
  class Client
    class Error < StandardError; end

    BASE_URL = 'https://site.api.espn.com/apis/site/v2/sports'.freeze
    # 範囲の指定（dates=20261201-20261207）は400になるので、1日ずつ取る。
    # 既定の件数で切れないよう、1日の試合数より十分大きくする
    EVENT_LIMIT = 1000

    def scoreboard(league, date:, group: nil)
      params = { dates: date.strftime('%Y%m%d'), limit: EVENT_LIMIT, groups: group }.compact
      uri = URI("#{BASE_URL}/#{league.espn_path}/scoreboard")
      uri.query = URI.encode_www_form(params)

      body = parse(get(uri), uri)
      # 想定外の応答を0件として扱うと、取り込みでその日の試合をすべて消してしまう
      raise Error, "No events in response: #{uri}" unless body['events'].is_a?(Array)

      body
    end

    private

    def get(uri)
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 10, read_timeout: 30) do |http|
        http.get(uri.request_uri, 'User-Agent' => 'us-sports-schedule')
      end
      raise Error, "HTTP #{response.code}: #{uri}" unless response.is_a?(Net::HTTPSuccess)

      response.body
    rescue Timeout::Error, SystemCallError, SocketError, OpenSSL::SSL::SSLError => e
      raise Error, "#{e.class}: #{e.message} (#{uri})"
    end

    def parse(body, uri)
      JSON.parse(body)
    rescue JSON::ParserError => e
      raise Error, "Invalid JSON: #{e.message} (#{uri})"
    end
  end
end
