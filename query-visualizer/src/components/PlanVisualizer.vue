<template>
  <div class="plan-visualizer">
    <div class="plan-header">
      <h4>Execution Plan Tree</h4>
      <div class="legend">
        <div class="legend-item">
          <span class="legend-color low"></span>
          <span>Low Cost</span>
        </div>
        <div class="legend-item">
          <span class="legend-color medium"></span>
          <span>Medium Cost</span>
        </div>
        <div class="legend-item">
          <span class="legend-color high"></span>
          <span>High Cost / Seq Scan</span>
        </div>
      </div>
    </div>

    <div class="plan-content">
      <div v-if="plan" class="plan-tree">
        <PlanNode :node="plan.Plan || plan" :depth="0" />
      </div>
      <div v-else class="no-plan">
        No execution plan available
      </div>
    </div>

    <div class="plan-footer">
      <div class="info-text">
        Click on nodes to expand/collapse. Color indicates performance impact.
      </div>
    </div>
  </div>
</template>

<script setup>
import PlanNode from './PlanNode.vue'

defineProps({
  plan: {
    type: Object,
    required: true
  }
})
</script>

<style scoped>
.plan-visualizer {
  background: #ffffff;
  border-radius: 8px;
  border: 1px solid #e5e7eb;
  overflow: hidden;
}

.plan-header {
  padding: 16px 20px;
  background: #f9fafb;
  border-bottom: 1px solid #e5e7eb;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.plan-header h4 {
  margin: 0;
  color: #111827;
  font-size: 16px;
  font-weight: 600;
}

.legend {
  display: flex;
  gap: 20px;
}

.legend-item {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 13px;
  color: #6b7280;
}

.legend-color {
  width: 20px;
  height: 20px;
  border-radius: 4px;
  border: 1px solid rgba(0, 0, 0, 0.1);
}

.legend-color.low {
  background: #d1fae5;
}

.legend-color.medium {
  background: #fed7aa;
}

.legend-color.high {
  background: #fecaca;
}

.plan-content {
  padding: 20px;
  max-height: 600px;
  overflow-y: auto;
}

.plan-tree {
  min-width: 600px;
}

.no-plan {
  text-align: center;
  padding: 40px;
  color: #6b7280;
}

.plan-footer {
  padding: 12px 20px;
  background: #f9fafb;
  border-top: 1px solid #e5e7eb;
}

.info-text {
  font-size: 13px;
  color: #6b7280;
  text-align: center;
}

/* Scrollbar styling */
.plan-content::-webkit-scrollbar {
  width: 8px;
  height: 8px;
}

.plan-content::-webkit-scrollbar-track {
  background: #f1f1f1;
}

.plan-content::-webkit-scrollbar-thumb {
  background: #cbd5e1;
  border-radius: 4px;
}

.plan-content::-webkit-scrollbar-thumb:hover {
  background: #94a3b8;
}
</style>

