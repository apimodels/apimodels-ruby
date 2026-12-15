# frozen_string_literal: true

require "json"
require "net/http"
require "uri"

# Official zero-dependency Ruby SDK for APIMODELS (https://apimodels.app) —
# unified multimodal AI creation studio, Creator MCP platform (https://apimodels.app/mcp),
# and REST API covering 190+ video, image, audio, OCR, SVG, and chat models.
module Apimodels
  VERSION = "0.1.0"
  DEFAULT_BASE_URL = "https://api.apimodels.app/v1"
  DEFAULT_SITE_URL = "https://apimodels.app"

  class Error < StandardError; end

  class TaskFailedError < Error
    attr_reader :task_id, :fail_code

    def initialize(task_id, message, fail_code = nil)
      @task_id = task_id
      @fail_code = fail_code
      super("APIMODELS task #{task_id} failed ($0.00 charged): #{message}")
    end
  end

  class Client
    attr_reader :api_key, :base_url, :site_url

    def initialize(api_key: nil, base_url: DEFAULT_BASE_URL, site_url: DEFAULT_SITE_URL, timeout: 60)
      @api_key = (api_key || ENV["APIMODELS_API_KEY"] || "").strip
      @base_url = base_url.sub(%r{/+$}, "")
      @site_url = site_url.sub(%r{/+$}, "")
      @timeout = timeout
    end

    def balance
      env = request_json("GET", "#{@base_url}/balance", nil, auth_required: true)
      env["data"] || {}
    end

    def reliability
      request_json("GET", "#{@site_url}/api/v1/reliability", nil, auth_required: false)
    end

    def chat_completion(model:, messages:, **opts)
      payload = { model: model, messages: messages }.merge(opts)
      request_json("POST", "#{@base_url}/chat/completions", payload, auth_required: true)
    end

    def submit_video(model:, **params)
      submit_generation("video", { model: model }.merge(params))
    end

    def promote_kling45_draft(draft_task_id, model: "kling-4.5-preview")
      submit_video(model: model, draft_task_id: draft_task_id)
    end

    def generate_video(model:, poll_interval: 5.0, timeout: 600.0, **params)
      submitted = submit_video(model: model, **params)
      return submitted if submitted["state"] == "completed" && Array(submitted["resultUrls"]).any?

      wait_for_task("video", submitted["taskId"], poll_interval: poll_interval, timeout: timeout)
    end

    def submit_image(model:, prompt:, **params)
      submit_generation("images", { model: model, prompt: prompt }.merge(params))
    end

    def generate_image(model:, prompt:, poll_interval: 2.0, timeout: 300.0, **params)
      submitted = submit_image(model: model, prompt: prompt, **params)
      return submitted if submitted["state"] == "completed" && Array(submitted["resultUrls"]).any?

      wait_for_task("images", submitted["taskId"], poll_interval: poll_interval, timeout: timeout)
    end

    def get_task(kind, task_id)
      encoded = URI.encode_www_form_component(task_id.to_s)
      env = request_json("GET", "#{@base_url}/#{kind}/generations?task_id=#{encoded}", nil, auth_required: true)
      normalize_task(env["data"] || {}, task_id)
    end

    def wait_for_task(kind, task_id, poll_interval: 5.0, timeout: 600.0)
      deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + timeout
      loop do
        task = get_task(kind, task_id)
        return task if task["state"] == "completed"

        if task["state"] == "failed"
          raise TaskFailedError.new(task_id, task["failMsg"] || task["failCode"] || "unknown error", task["failCode"])
        end

        if Process.clock_gettime(Process::CLOCK_MONOTONIC) + poll_interval > deadline
          raise Error, "Timed out waiting for APIMODELS task #{task_id}"
        end

        sleep(poll_interval)
      end
    end

    private

    def submit_generation(kind, payload)
      env = request_json("POST", "#{@base_url}/#{kind}/generations", payload, auth_required: true)
      data = env["data"]
      if data.is_a?(Array)
        urls = data.filter_map { |item| item["url"] if item.is_a?(Hash) && item["url"].is_a?(String) }
        return { "taskId" => "", "state" => "completed", "resultUrls" => urls } unless urls.empty?
      end
      raise Error, (env["msg"] || env["message"] || "Generation rejected").to_s unless data.is_a?(Hash)

      normalize_task(data, "")
    end

    def normalize_task(data, fallback_id)
      urls = Array(data["resultUrls"])
      if urls.empty? && data["resultJson"]
        rj = data["resultJson"].is_a?(String) ? (JSON.parse(data["resultJson"]) rescue {}) : data["resultJson"]
        urls = Array(rj["resultUrls"]) if rj.is_a?(Hash)
      end
      out = data.dup
      out["taskId"] = (data["taskId"].to_s.empty? ? fallback_id.to_s : data["taskId"].to_s)
      out["resultUrls"] = urls.select { |u| u.is_a?(String) && !u.empty? }
      out
    end

    def request_json(method, url, payload, auth_required:)
      raise Error, "API key required: pass api_key: or set APIMODELS_API_KEY (https://apimodels.app)" if auth_required && @api_key.empty?

      uri = URI.parse(url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == "https")
      http.open_timeout = @timeout
      http.read_timeout = @timeout

      req_class = method == "POST" ? Net::HTTP::Post : Net::HTTP::Get
      req = req_class.new(uri.request_uri)
      req["Accept"] = "application/json"
      req["User-Agent"] = "apimodels-ruby/#{VERSION} (+https://apimodels.app)"
      req["Authorization"] = "Bearer #{@api_key}" unless @api_key.empty?
      if payload
        req["Content-Type"] = "application/json"
        req.body = JSON.generate(payload)
      end

      resp = http.request(req)
      parsed = (JSON.parse(resp.body.to_s) rescue {})
      if resp.code.to_i >= 400
        err_msg = parsed.is_a?(Hash) ? (parsed["msg"] || parsed["message"] || parsed.dig("error", "message")) : nil
        raise Error, "APIMODELS HTTP #{resp.code}: #{err_msg || resp.body}"
      end
      parsed.is_a?(Hash) ? parsed : {}
    end
  end
end
