require 'spec_helper'
require 'sneakers'
require 'bigdecimal'

describe Sneakers::Utils do
  describe '::parse_workers' do
    before(:all) do
      class Foo; end
      class Bar; end
      class Baz
        class Quux; end
        class Corge; end
      end
    end

    describe 'given a single class name' do
      describe 'without namespace' do
        it 'returns the worker class name' do
          _(Sneakers::Utils.parse_workers('Foo')).must_equal([[Foo],[]])
        end
      end

      describe 'with namespace' do
        it 'returns the worker class name' do
          _(Sneakers::Utils.parse_workers('Baz::Quux')).must_equal([[Baz::Quux],[]])
        end
      end
    end

    describe 'given a list of class names' do
      describe 'without namespaces' do
        it 'returns all worker class names' do
          _(Sneakers::Utils.parse_workers('Foo,Bar')).must_equal([[Foo,Bar],[]])
        end
      end

      describe 'with namespaces' do
        it 'returns all worker class names' do
          workers = Sneakers::Utils.parse_workers('Baz::Quux,Baz::Corge')
          _(workers).must_equal([[Baz::Quux,Baz::Corge],[]])
        end
      end
    end
  end

  describe '::scrub_strings' do
    it 'reads a binary string as UTF-8' do
      string = Sneakers::Utils.scrub_strings("caf\xC3\xA9".b)
      _(string).must_equal('café')
      _(string.encoding).must_equal(Encoding::UTF_8)
    end

    it 'escapes bytes that are not UTF-8 in a binary string' do
      _(Sneakers::Utils.scrub_strings("caf\xE9 \x89\xFF".b)).must_equal('caf\xE9 \x89\xFF')
    end

    it 'escapes invalid bytes in a UTF-8 string' do
      _(Sneakers::Utils.scrub_strings("caf\xFF")).must_equal('caf\xFF')
    end

    it 'keeps a valid string in another encoding as is' do
      string = 'café'.encode(Encoding::ISO_8859_1)
      _(Sneakers::Utils.scrub_strings(string)).must_equal(string)
    end

    it 'converts the keys and values of a hash' do
      _(Sneakers::Utils.scrub_strings("k\xC3\xA9".b => "v\xC3\xA9".b)).must_equal('ké' => 'vé')
    end

    it 'converts strings nested in arrays and hashes' do
      value = { headers: { 'x-death' => [{ 'routing-keys' => ["caf\xC3\xA9".b] }] } }
      _(Sneakers::Utils.scrub_strings(value)).must_equal(headers: { 'x-death' => [{ 'routing-keys' => ['café'] }] })
    end

    it 'keeps values that are not strings as is' do
      value = { count: 1, ratio: 1.5, price: BigDecimal('1.5'), time: Time.at(0), yes: true, no: false, reason: :reject, missing: nil }
      _(Sneakers::Utils.scrub_strings(value)).must_equal(value)
    end

    it 'does not modify the given value' do
      string = "caf\xC3\xA9".b
      value = { 'topic' => string }
      Sneakers::Utils.scrub_strings(value)
      _(value['topic']).must_be_same_as(string)
      _(string.encoding).must_equal(Encoding::BINARY)
    end
  end
end
