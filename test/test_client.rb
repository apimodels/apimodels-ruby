# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "apimodels"
require "socket"

server = TCPServer.new("127.0.0.1", 0)
port = server.addr[1]

responses = [
  '{"code":200,"data":{"balance":55.0,"total":60.0,"frozen":0.0,"currency":"USD"}}',
  '{"code":200,"data":{"taskId":"vid_480p_rb","state":"queued"}}',
  '{"code":200,"data":{"taskId":"vid_480p_rb","state":"completed","resultUrls":["https://cdn.apimodels.app/rb.mp4"]}}',
  '{"code":200,"data":{"taskId":"vid_1080p_rb","state":"queued"}}'
]

thread = Thread.new do
  responses.each do |body|
    sock = server.accept
    while (line = sock.gets) && line != "\r\n"
      content_len = $1.to_i if line =~ /^Content-Length:\s*(\d+)/i
    end
    sock.read(content_len) if defined?(content_len) && content_len.to_i > 0
    sock.write("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n#{body}")
    sock.flush
    sock.close
  end
end

client = Apimodels::Client.new(api_key: "sk-test", base_url: "http://127.0.0.1:#{port}/v1")
raise "balance mismatch" unless client.balance["balance"] == 55.0

done = client.generate_video(model: "kling-4.5-preview", prompt: "Anime", resolution: "480p", poll_interval: 0.01)
raise "video url mismatch" unless done["resultUrls"] == ["https://cdn.apimodels.app/rb.mp4"]

promoted = client.promote_kling45_draft(done["taskId"])
raise "promote mismatch" unless promoted["taskId"] == "vid_1080p_rb"

thread.join
server.close
puts "Ruby SDK tests passed!"
