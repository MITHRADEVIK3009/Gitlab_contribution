# frozen_string_literal: true

class CellManager
  GDK_ROOT = Pathname.new(__dir__).parent
  CELL_ROOT = "#{GDK.root}/gitlab-cells".freeze

  PORT_BASE_OFFSET = 12000
  PORT_OFFSET = 150

  Result = Struct.new("Result", :success?)

  def self.are_we_in_a_cell?(config:)
    cells = config[:cells]
    return false unless cells

    cells[:port_offset].positive?
  end

  def up
    return true unless enabled?

    cells.each_with_index.all? do |cell, index|
      break unless gdk_build(cell, PORT_BASE_OFFSET + (index * PORT_OFFSET))

      sh = run_in_cell(cell[:name], %w[reconfigure])
      if sh.success?
        GDK::Output.success("Cell #{cell[:name]} is ready.")
      else
        GDK::Output.error("Cell #{cell[:name]} failed to reconfigure.")
      end

      sh.success?
    end
  end

  def update
    return true unless enabled?

    cells.all? do |cell|
      GDK::Output.info("Updating cell #{cell[:name]}")
      run_in_cell(cell[:name], %w[update]).success?
    end
  end

  def start
    return true unless enabled?

    cells.all? do |cell|
      run_in_cell(cell[:name], %w[start]).success?
    end
  end

  def stop
    return true unless enabled?

    cells.all? do |cell|
      run_in_cell(cell[:name], %w[stop]).success?
    end
  end

  def restart
    return true unless enabled?

    cells.all? do |cell|
      run_in_cell(cell[:name], %w[restart]).success?
    end
  end

  def status
    return true unless enabled?

    cells.all? do |cell|
      GDK::Output.info(cell[:name])
      run_in_cell(cell[:name], %w[status]).success?
    end
  end

  def run_in_cell(name, args, quiet: false)
    return Result.new(false) unless enabled?

    cell = cells.find { |cell| cell[:name] == name }
    unless cell
      GDK::Output.error("Cell #{name} not found. #{help_cell_list}")
      return Result.new(false)
    end

    dir = directory_for_cell(cell)
    unless Dir.exist?(dir)
      GDK::Output.error("Cell #{cell[:name]} doesn’t exist yet, run `gdk cells up` first.")
      return Result.new(false)
    end

    sh = GDK::Shellout.new("gdk #{args.join ' '};", chdir: dir)
    sh.execute(display_output: !quiet)

    sh
  end

  def enabled?
    GDK.config.cells.enabled
  end

  def cell_exist?(name)
    cells.any? { |cell| cell[:name] == name }
  end

  def get_config_for(name)
    dir = Pathname.new(directory_for_cell(name))
    yml_path = dir.join('gdk.yml')
    return unless yml_path.exist?

    yml = YAML.safe_load(yml_path.read)
    GDK::Config.new(yaml: yml)
  end

  private

  def gdk_build(cell, port_offset)
    gdk_directory = directory_for_cell(cell)
    unless Dir.exist?(gdk_directory)
      GDK::Output.info("Cloning into GDK for #{cell[:name]}")
      # TODO use YAML value, or default
      sh = GDK::Shellout.new(*%W[git clone #{GDK.root} #{gdk_directory}])
      sh.execute
      return false unless sh.success?

      gdk_set_if_needed(gdk_directory, 'asdf.opt_out', 'true') if GDK.config.asdf.opt_out
      gdk_set_if_needed(gdk_directory, 'cells.port_offset', port_offset.to_s)

      return false unless gdk_install(cell)
    end

    gdk_set_if_needed(gdk_directory, 'cells.port_offset', port_offset.to_s)
    gdk_set_if_needed(gdk_directory, 'cells.enabled', 'false')
    gdk_set_if_needed(gdk_directory, 'gitlab_http_router.enabled', 'false')

    true
  end

  def gdk_set_if_needed(dir, key, value)
    gdk_set(dir, key, value) unless gdk_get(dir, key) == value
  end

  def gdk_set(dir, key, value)
    key = "'#{key}'" if key.include?('"')
    value = "'#{value}'" if value.include?('"')

    # Force shell invocation by adding ';'
    # This is necessary to make `gdk` command work in the right directory.
    cmd = "gdk config set #{key} #{value};"

    sh = GDK::Shellout.new(cmd, chdir: dir)
    sh.execute

    raise "Failed to gdk set" unless sh.success?
  end

  def gdk_get(dir, key)
    key = "'#{key}'" if key.include?('"')

    # Force shell invocation by adding ';'
    # This is necessary to make `gdk` command work in the right directory.
    cmd = "gdk config get #{key};"

    sh = GDK::Shellout.new(cmd, chdir: dir)
    sh.execute(display_output: false)

    raise "#{dir}: failed to gdk get #{key}" unless sh.success?

    sh.read_stdout
  end

  def gdk_install(cell)
    pathname = directory_for_cell(cell)
    return if Dir.exist?("#{pathname}/gitlab")

    gitlab_repo = "#{GDK.root}/gitlab"
    # Force shell invocation by adding ';'
    # This is necessary to make `gdk` command work in the right directory.
    # TODO use YAML value, or default
    cmd = "gdk install gitlab_repo=#{gitlab_repo};"
    sh = GDK::Shellout.new(cmd, chdir: pathname)
    sh.execute

    raise "Failed to gdk install" unless sh.success?

    true
  end

  def help_cell_list
    return "Check doc/howto/cells.md on how to add local cell instances." if cells.empty?

    "Found: #{cells.map(&:name).join(', ')}."
  end

  def cells
    GDK.config.cells.instances.elems
  end

  def directory_for_cell(cell)
    "#{CELL_ROOT}/#{cell['name']}"
  end
end
