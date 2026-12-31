class Sneakers::Utils
  def self.make_worker_id(namespace)
    "worker-#{namespace}:#{'1'}:#{rand(36**6).floor.to_s(36)}"  # jid, worker id. include date.
  end
  def self.parse_workers(workerstring)
    missing_workers = []
    workers = (workerstring || '').split(',').map do |k|
      begin
        w = Kernel.const_get(k)
      rescue
        missing_workers << k
      end
      w
    end.compact

    [workers, missing_workers]
  end

  # JSON cannot be generated from the binary strings Bunny returns, so they are read as UTF-8.
  def self.scrub_strings(value)
    case value
    when Hash then value.to_h { |k, v| [scrub_strings(k), scrub_strings(v)] }
    when Array then value.map { |v| scrub_strings(v) }
    when String
      value = value.dup.force_encoding(Encoding::UTF_8) if value.encoding == Encoding::BINARY
      value.scrub { |invalid| invalid.each_byte.map { |byte| format('\x%02X', byte) }.join }
    else value
    end
  end
end
