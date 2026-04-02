<template>
  <div class="node" :style="{ marginLeft: depth * 30 + 'px' }">
    <div class="node-header" :class="severityClass" @click="toggleExpanded" :title="getNodeTypeDescription(node['Node Type'])">
      <span class="expand-icon" v-if="hasChildren">{{ expanded ? '▼' : '▶' }}</span>
      <strong>{{ node['Node Type'] }}</strong>
      <span v-if="node['Relation Name']" class="relation-name"> on {{ node['Relation Name'] }}</span>
      <span v-if="node['Alias']" class="alias"> ({{ node['Alias'] }})</span>
      <span class="node-help" :title="getNodeTypeDescription(node['Node Type'])">ⓘ</span>
    </div>

    <div class="node-details">
      <div class="detail-item" title="Estimated computational effort for this operation">
        <label>Cost:</label>
        <span>{{ formatCost(node['Total Cost']) }}</span>
      </div>
      <div class="detail-item" title="Number of rows processed by this operation">
        <label>Rows:</label>
        <span>{{ node['Actual Rows'] || node['Plan Rows'] || 'N/A' }}</span>
      </div>
      <div class="detail-item" v-if="node['Actual Time']" title="Actual execution time for this operation">
        <label>Time:</label>
        <span>{{ formatTime(node['Actual Time']) }}</span>
      </div>
      <div class="detail-item" v-if="node['Shared Hit Blocks']" title="Number of data blocks read from cache">
        <label>Buffers:</label>
        <span>{{ node['Shared Hit Blocks'] }} hit</span>
      </div>
    </div>

    <div v-if="node['Filter']" class="node-info">
      <label>Filter:</label> {{ node['Filter'] }}
    </div>
    <div v-if="node['Index Cond']" class="node-info">
      <label>Index Cond:</label> {{ node['Index Cond'] }}
    </div>
    <div v-if="node['Join Type']" class="node-info">
      <label>Join Type:</label> {{ node['Join Type'] }}
    </div>

    <div v-if="hasChildren && expanded" class="node-children">
      <PlanNode
        v-for="(child, index) in node.Plans"
        :key="index"
        :node="child"
        :depth="depth + 1"
      />
    </div>
  </div>
</template>

<script setup>
import { computed, ref } from 'vue'

const props = defineProps({
  node: {
    type: Object,
    required: true
  },
  depth: {
    type: Number,
    default: 0
  }
})

const expanded = ref(true)

const hasChildren = computed(() => {
  return props.node.Plans && props.node.Plans.length > 0
})

const severityClass = computed(() => {
  const cost = props.node['Total Cost'] || 0
  const nodeType = props.node['Node Type']
  
  // Sequential scans are always highlighted
  if (nodeType === 'Seq Scan') return 'severity-high'
  
  // Cost-based severity
  if (cost > 1000) return 'severity-high'
  if (cost > 100) return 'severity-medium'
  return 'severity-low'
})

function toggleExpanded() {
  if (hasChildren.value) {
    expanded.value = !expanded.value
  }
}

function formatCost(cost) {
  if (!cost) return 'N/A'
  return cost.toFixed(2)
}

function formatTime(time) {
  if (!time) return 'N/A'
  if (Array.isArray(time)) {
    return `${time[0].toFixed(2)}ms`
  }
  return `${time.toFixed(2)}ms`
}

function getNodeTypeDescription(nodeType) {
  const descriptions = {
    'Seq Scan': 'Sequential Scan - Reads every row in the table. Fast for small tables, slow for large ones. Consider adding an index if this appears on large tables with WHERE clauses.',
    'Index Scan': 'Index Scan - Uses an index to quickly find specific rows. Much faster than sequential scans for large tables when filtering data.',
    'Index Only Scan': 'Index Only Scan - Retrieves all needed data directly from the index without accessing the table. Very efficient!',
    'Bitmap Index Scan': 'Bitmap Index Scan - Creates a bitmap of matching rows from an index. Often used when multiple indexes are combined.',
    'Bitmap Heap Scan': 'Bitmap Heap Scan - Fetches rows from the table using a bitmap created by index scans. Efficient for fetching multiple scattered rows.',
    'Nested Loop': 'Nested Loop Join - For each row in the outer table, scans the inner table. Good for small result sets or when the inner table has an index.',
    'Hash Join': 'Hash Join - Builds a hash table from one input and probes it with the other. Efficient for larger datasets.',
    'Merge Join': 'Merge Join - Joins two sorted inputs. Very efficient when both inputs are already sorted.',
    'Aggregate': 'Aggregate - Performs aggregation operations like COUNT, SUM, AVG, etc. Can be expensive on large datasets.',
    'Sort': 'Sort - Sorts the result set. Can be expensive for large datasets. Consider using indexes to avoid sorting.',
    'Limit': 'Limit - Restricts the number of rows returned. Very efficient way to improve performance when you don\'t need all results.',
    'Hash': 'Hash - Creates a hash table for use in a hash join. Memory-intensive for large datasets.',
    'Materialize': 'Materialize - Stores intermediate results in memory. Used to avoid re-computing expensive operations.',
    'Unique': 'Unique - Removes duplicate rows. Requires sorted input or uses hashing.',
    'Gather': 'Gather - Collects results from parallel worker processes. Indicates parallel query execution.',
    'Gather Merge': 'Gather Merge - Collects and merges sorted results from parallel workers.',
  }

  return descriptions[nodeType] || `${nodeType} - A database operation node. Hover over details for more information.`
}
</script>

<style scoped>
.node {
  margin: 8px 0;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
}

.node-header {
  padding: 12px 16px;
  border-radius: 6px;
  margin-bottom: 8px;
  cursor: pointer;
  transition: all 0.2s;
  display: flex;
  align-items: center;
  gap: 8px;
  border-left: 4px solid transparent;
}

.node-help {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 18px;
  height: 18px;
  background: rgba(255, 255, 255, 0.3);
  color: rgba(0, 0, 0, 0.5);
  border-radius: 50%;
  font-size: 12px;
  font-weight: 600;
  cursor: help;
  transition: all 0.2s;
  margin-left: auto;
}

.node-help:hover {
  background: rgba(255, 255, 255, 0.9);
  color: #3b82f6;
  transform: scale(1.1);
}

.node-header:hover {
  transform: translateX(2px);
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
}

.expand-icon {
  font-size: 12px;
  color: #6b7280;
  width: 16px;
  display: inline-block;
}

.relation-name {
  color: #3b82f6;
  font-weight: 500;
}

.alias {
  color: #6b7280;
  font-size: 14px;
}

.severity-low {
  background: #d1fae5;
  border-left-color: #10b981;
}

.severity-medium {
  background: #fed7aa;
  border-left-color: #f59e0b;
}

.severity-high {
  background: #fecaca;
  border-left-color: #ef4444;
}

.node-details {
  display: flex;
  gap: 20px;
  flex-wrap: wrap;
  margin-bottom: 8px;
  padding-left: 24px;
}

.detail-item {
  display: flex;
  gap: 6px;
  font-size: 14px;
}

.detail-item label {
  color: #6b7280;
  font-weight: 500;
}

.detail-item span {
  color: #111827;
}

.node-info {
  padding: 8px 16px;
  background: #f9fafb;
  border-radius: 4px;
  margin: 4px 0 4px 24px;
  font-size: 13px;
  color: #374151;
}

.node-info label {
  font-weight: 600;
  color: #6b7280;
}

.node-children {
  margin-top: 8px;
  border-left: 2px solid #e5e7eb;
  padding-left: 8px;
}
</style>

