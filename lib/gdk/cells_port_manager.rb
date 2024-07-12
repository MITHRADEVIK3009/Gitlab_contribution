# frozen_string_literal: true

module GDK
  class CellsPortManager < GDK::PortManager
    def default_port_for_service(name)
      service = resolve_service(name)
      service[:index] + @config.cells.port_offset
    end
  end
end
