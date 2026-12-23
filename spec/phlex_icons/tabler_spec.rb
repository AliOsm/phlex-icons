# frozen_string_literal: true

require 'spec_helper'

RSpec.describe PhlexIcons::Tabler do
  filled_variants = described_class.constants.grep(/Filled\z/)

  it 'renders every filled variant class' do
    failures = filled_variants.reject do |name|
      described_class.const_get(name).new.call.include?('<svg')
    rescue NotImplementedError
      false
    end

    expect(failures).to be_empty
  end

  it 'does not define a filled variant class for outline-only icons' do
    expect(described_class.const_defined?(:ArrowBack)).to be(true)
    expect(described_class.const_defined?(:ArrowBackFilled)).to be(false)
  end
end
