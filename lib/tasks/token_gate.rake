# frozen_string_literal: true

namespace :token_gate do
  desc "Create a new API token. Usage: rails token_gate:create NAME=my-service [EXPIRES_IN=30d]"
  task create: :environment do
    name = ENV.fetch("NAME") { abort "Usage: rails token_gate:create NAME=my-service [EXPIRES_IN=30d]" }

    expires_at = if ENV["EXPIRES_IN"]
      parse_duration(ENV["EXPIRES_IN"])
    end

    record, raw_token = TokenGate.create!(name: name, expires_at: expires_at)

    puts ""
    puts "  Token created successfully!"
    puts "  ─────────────────────────────────────────"
    puts "  Name:       #{record.name}"
    puts "  Token:      #{raw_token}"
    puts "  Expires:    #{record.expires_at&.iso8601 || "never"}"
    puts "  ─────────────────────────────────────────"
    puts "  ⚠  Save this token now. It cannot be retrieved later."
    puts ""
  end

  desc "List all API tokens"
  task list: :environment do
    tokens = TokenGate.list

    if tokens.empty?
      puts "  No tokens found."
      next
    end

    puts ""
    puts "  %-20s %-8s %-22s %-22s" % %w[Name Active LastUsed Expires]
    puts "  " + "─" * 76

    tokens.each do |t|
      puts "  %-20s %-8s %-22s %-22s" % [
        t.name,
        t.active ? "yes" : "NO",
        t.last_used_at&.strftime("%Y-%m-%d %H:%M") || "never",
        t.expires_at&.strftime("%Y-%m-%d %H:%M") || "never"
      ]
    end
    puts ""
  end

  desc "Revoke an API token. Usage: rails token_gate:revoke NAME=my-service"
  task revoke: :environment do
    name = ENV.fetch("NAME") { abort "Usage: rails token_gate:revoke NAME=my-service" }
    token = TokenGate.revoke!(name)
    puts "  Token '#{token.name}' has been revoked."
  end

  desc "Rotate a token (revoke old + create new). Usage: rails token_gate:rotate NAME=my-service"
  task rotate: :environment do
    name = ENV.fetch("NAME") { abort "Usage: rails token_gate:rotate NAME=my-service" }

    old = TokenGate::ApiToken.find_by(name: name, active: true)
    abort "  No active token found for '#{name}'" unless old

    expires_at = old.expires_at
    TokenGate.revoke!(name)

    # Create with same name (revoked record stays for audit)
    old.update_column(:name, "#{name}-revoked-#{Time.current.strftime("%Y%m%d%H%M%S")}")

    record, raw_token = TokenGate.create!(name: name, expires_at: expires_at)

    puts ""
    puts "  Token rotated successfully!"
    puts "  ─────────────────────────────────────────"
    puts "  Name:       #{record.name}"
    puts "  New Token:  #{raw_token}"
    puts "  Expires:    #{record.expires_at&.iso8601 || "never"}"
    puts "  ─────────────────────────────────────────"
    puts "  ⚠  Save this token now. It cannot be retrieved later."
    puts ""
  end

  def parse_duration(str)
    amount = str.to_i
    case str
    when /h$/i then Time.current + amount.hours
    when /d$/i then Time.current + amount.days
    when /w$/i then Time.current + amount.weeks
    when /m$/i then Time.current + amount.months
    when /y$/i then Time.current + amount.years
    else
      abort "  Invalid EXPIRES_IN format. Use: 24h, 30d, 4w, 6m, 1y"
    end
  end
end
