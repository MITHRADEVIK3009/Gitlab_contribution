# frozen_string_literal: true

# Represents Dag pipeline
module Gitlab
  module Ci
    class YamlProcessor
      class Dag
        include TSort

        def initialize(nodes)
          @nodes = nodes
        end

        def self.order(jobs)
          new(jobs).tsort
        end

        def self.check_circular_dependencies!(jobs)
          new(jobs).tsort
        rescue TSort::Cyclic => e
          if e.message.start_with?("self-dependency")
            raise ValidationError, "The pipeline has a self-dependency: #{e.message.split(': ')[1]}"
          end

          if e.message.start_with?("topological sort failed:")
            job_cycle = Gitlab::Json.parse(e.message.split(": ")[1])
            job_cycle.append(job_cycle[0])
            arrow_entity = "\u2192".encode('UTF-8')
            formatted_arrow_entity = " #{arrow_entity} "
            raise ValidationError, "The pipeline has circular dependencies: #{job_cycle.join(formatted_arrow_entity)}"
          end

          # In the case of another Cyclic error being raised, print the message raw
          raise ValidationError, "The pipeline is invalid: #{e.message}"
        end

        def tsort_each_child(node, &block)
          return unless @nodes[node]

          raise TSort::Cyclic, "self-dependency: #{node}" if @nodes[node].include?(node)

          @nodes[node].each(&block)
        end

        def tsort_each_node(&block)
          @nodes.each_key(&block)
        end
      end
    end
  end
end
