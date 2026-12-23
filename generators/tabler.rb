# frozen_string_literal: true

require_relative 'helper'

REPO_URL = 'https://github.com/tabler/tabler-icons.git'
REPO_NAME = 'tabler-tabler-icons'
ICONS_PACK_MODULE_PATH = 'lib/phlex-icons/tabler.rb'
ICONS_PACK_PATH = 'lib/phlex-icons/tabler'
VARIANTS = %i[filled outline].freeze

TEMPLATE = ERB.new <<~TEMPLATE
  # frozen_string_literal: true

  # rubocop:disable #{ROBOCOP_DISABLE_WARNINGS}
  module PhlexIcons
    module Tabler
      class <%= icon_name %> < Base
        def filled
          <%= filled_icon %>
        end

        def outline
          <%= outline_icon %>
        end
      end
    end
  end
  # rubocop:enable #{ROBOCOP_DISABLE_WARNINGS}
TEMPLATE

VARIANT_TEMPLATE = ERB.new <<~VARIANT_TEMPLATE
  # frozen_string_literal: true

  # rubocop:disable #{ROBOCOP_DISABLE_WARNINGS}
  module PhlexIcons
    module Tabler
      class <%= icon_name %><%= variant.to_s.capitalize %> < Base
        def view_template
          render <%= icon_name %>.new(variant: :<%= variant %>, **attrs)
        end
      end
    end
  end
  # rubocop:enable #{ROBOCOP_DISABLE_WARNINGS}
VARIANT_TEMPLATE

def main
  run_generator do
    new_version = JSON.parse(File.read("generators/#{REPO_NAME}/package.json"))['version']
    update_icon_path_version(new_version)

    icon_file_names.tqdm.each { create_icon_component(_1) }
  end
end

def icon_file_names
  Dir.glob("generators/#{REPO_NAME}/icons/outline/*").map { |file| File.basename(file) }
end

def create_icon_component(icon_file_name)
  File.write(
    File.join(ICONS_PACK_PATH, component_file_name(icon_file_name)),
    TEMPLATE.result_with_hash(
      icon_name: component_class_name(icon_file_name),
      filled_icon: read_and_convert_icon(variant_icon_file_path(icon_file_name, :filled)),
      outline_icon: read_and_convert_icon(variant_icon_file_path(icon_file_name, :outline))
    )
  )

  available_variants(icon_file_name).each do |variant|
    File.write(
      File.join(ICONS_PACK_PATH, variant_component_file_name(icon_file_name, variant)),
      VARIANT_TEMPLATE.result_with_hash(
        icon_name: component_class_name(icon_file_name),
        variant: variant
      )
    )
  end
end

def read_and_convert_icon(icon_file_path)
  return 'raise NotImplementedError' unless File.exist?(icon_file_path)

  icon_file_content = File.read(icon_file_path)
                          .gsub!(/<!--.*?-->/m, '')
                          .sub('width="24"', '')
                          .sub('height="24"', '')

  Phlexing::Converter.convert(icon_file_content).sub('svg(', "svg(\n**attrs,")
end

# Many Tabler icons are outline-only, so don't expose a variant class that can't be rendered.
def available_variants(icon_file_name)
  VARIANTS.select { |variant| File.exist?(variant_icon_file_path(icon_file_name, variant)) }
end

def variant_icon_file_path(icon_file_name, variant)
  "generators/#{REPO_NAME}/icons/#{variant}/#{icon_file_name}"
end

main if __FILE__ == $PROGRAM_NAME
