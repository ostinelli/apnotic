require 'base64'
require 'openssl'
require 'json'

module Apnotic
  class ProviderToken
    def initialize(key, team_id, key_id)
      @key     = OpenSSL::PKey::EC.new(key)
      @team_id = team_id
      @key_id  = key_id
    end

    def token
      # build the signing input only once: the payload contains the current time, which may change in between
      signing_input = [encode(header), encode(payload)].join(".")
      [signing_input, encode(signature(signing_input))].join(".")
    end

    private

    def header
      JSON.generate({
        alg: "ES256",
        kid: @key_id
      })
    end

    def payload
      JSON.generate({
        iss: @team_id,
        iat: Time.now.utc.to_i
      })
    end

    def signature(data)
      digest = OpenSSL::Digest::SHA256.new().digest(data)
      @key.dsa_sign_asn1(digest)
    end

    def encode(data)
      Base64.encode64(data).tr('+/', '-_').gsub(/[\n=]/, '')
    end
  end
end