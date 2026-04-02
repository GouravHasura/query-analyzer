<template>
  <div class="performance-analysis">
    <!-- Help Section -->
    <div class="help-section">
      <h4>📚 Understanding Query Performance</h4>
      <div class="help-grid">
        <div class="help-card">
          <div class="help-icon">⏱️</div>
          <div class="help-content">
            <h5>Execution Time</h5>
            <p>The actual time taken to run your query. This is what your users experience. Lower is better!</p>
            <ul>
              <li><strong>&lt; 100ms:</strong> Excellent</li>
              <li><strong>100-200ms:</strong> Good</li>
              <li><strong>&gt; 200ms:</strong> Needs optimization</li>
            </ul>
          </div>
        </div>

        <div class="help-card">
          <div class="help-icon">💰</div>
          <div class="help-content">
            <h5>Cost</h5>
            <p>An arbitrary unit representing computational effort. Use it to compare different query approaches.</p>
            <p><strong>Tip:</strong> Lower cost usually means faster execution, but execution time is what really matters.</p>
          </div>
        </div>

        <div class="help-card">
          <div class="help-icon">🔍</div>
          <div class="help-content">
            <h5>Sequential Scan (Seq Scan)</h5>
            <p>Reading every row in a table from start to finish.</p>
            <p><strong>When it's OK:</strong> Small tables (&lt;1000 rows)</p>
            <p><strong>When it's bad:</strong> Large tables with WHERE filters</p>
            <p><strong>Fix:</strong> Add an index on filtered columns</p>
          </div>
        </div>

        <div class="help-card">
          <div class="help-icon">📇</div>
          <div class="help-content">
            <h5>Index Scan</h5>
            <p>Using an index to quickly find specific rows, like using a book's index instead of reading every page.</p>
            <p><strong>Much faster</strong> than sequential scans for large tables when you're filtering data.</p>
          </div>
        </div>

        <div class="help-card">
          <div class="help-icon">🔗</div>
          <div class="help-content">
            <h5>Nested Loop / Hash Join</h5>
            <p><strong>Nested Loop:</strong> Good for small result sets</p>
            <p><strong>Hash Join:</strong> Better for larger datasets</p>
            <p><strong>Tip:</strong> Ensure join columns are indexed for best performance</p>
          </div>
        </div>

        <div class="help-card">
          <div class="help-icon">📊</div>
          <div class="help-content">
            <h5>Aggregate Operations</h5>
            <p>Operations like COUNT, SUM, AVG, GROUP BY.</p>
            <p><strong>Tip:</strong> Aggregates on large datasets can be slow. Consider materialized views for frequently-used aggregations.</p>
          </div>
        </div>
      </div>
    </div>

    <div class="metrics-section">
      <h4>📈 Performance Metrics</h4>
      <div class="metric-grid">
        <div class="metric-card" title="The actual time your query took to execute. This is what users experience.">
          <div class="metric-icon" :class="getTimeClass(analysis.metrics.executionTime)">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <circle cx="12" cy="12" r="10"></circle>
              <polyline points="12 6 12 12 16 14"></polyline>
            </svg>
          </div>
          <div class="metric-content">
            <label>
              Execution Time
              <span class="metric-help" title="Lower is better. < 100ms is excellent, > 200ms needs optimization">ⓘ</span>
            </label>
            <span :class="getTimeClass(analysis.metrics.executionTime)">
              {{ analysis.metrics.executionTime.toFixed(2) }}ms
            </span>
            <small class="metric-description">{{ getTimeDescription(analysis.metrics.executionTime) }}</small>
          </div>
        </div>

        <div class="metric-card" title="Time PostgreSQL spent planning how to execute your query">
          <div class="metric-icon metric-neutral">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"></path>
            </svg>
          </div>
          <div class="metric-content">
            <label>
              Planning Time
              <span class="metric-help" title="Time spent by the query planner to determine the best execution strategy">ⓘ</span>
            </label>
            <span>{{ analysis.metrics.planningTime.toFixed(2) }}ms</span>
            <small class="metric-description">Query optimization time</small>
          </div>
        </div>

        <div class="metric-card" title="Estimated computational effort (arbitrary units). Use to compare different query approaches.">
          <div class="metric-icon metric-neutral">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <line x1="12" y1="1" x2="12" y2="23"></line>
              <path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"></path>
            </svg>
          </div>
          <div class="metric-content">
            <label>
              Total Cost
              <span class="metric-help" title="Lower cost usually means faster execution. Compare costs between different query plans.">ⓘ</span>
            </label>
            <span>{{ analysis.metrics.totalCost.toFixed(2) }}</span>
            <small class="metric-description">Computational effort estimate</small>
          </div>
        </div>

        <div class="metric-card" title="Number of rows returned by your query">
          <div class="metric-icon metric-neutral">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
              <circle cx="9" cy="7" r="4"></circle>
              <path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
              <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
            </svg>
          </div>
          <div class="metric-content">
            <label>
              Rows Returned
              <span class="metric-help" title="Total number of rows in the result set">ⓘ</span>
            </label>
            <span>{{ analysis.metrics.rowsReturned }}</span>
            <small class="metric-description">Result set size</small>
          </div>
        </div>
      </div>
    </div>

    <div v-if="analysis.issues.length > 0" class="issues-section">
      <h4>Issues Detected</h4>
      <div class="issues-list">
        <div
          v-for="(issue, index) in analysis.issues"
          :key="index"
          :class="['issue-card', `issue-${issue.severity}`]"
        >
          <div class="issue-icon">
            <svg v-if="issue.severity === 'high'" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <circle cx="12" cy="12" r="10"></circle>
              <line x1="12" y1="8" x2="12" y2="12"></line>
              <line x1="12" y1="16" x2="12.01" y2="16"></line>
            </svg>
            <svg v-else width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"></path>
              <line x1="12" y1="9" x2="12" y2="13"></line>
              <line x1="12" y1="17" x2="12.01" y2="17"></line>
            </svg>
          </div>
          <div class="issue-content">
            <div class="issue-severity">{{ issue.severity.toUpperCase() }}</div>
            <div class="issue-message">{{ issue.message }}</div>
          </div>
        </div>
      </div>
    </div>

    <div v-if="analysis.recommendations.length > 0" class="recommendations-section">
      <h4>💡 Optimization Recommendations</h4>
      <p class="section-description">Follow these suggestions to improve your query performance:</p>
      <div class="recommendations-list">
        <div
          v-for="(rec, index) in analysis.recommendations"
          :key="index"
          class="recommendation-card"
        >
          <div class="recommendation-icon">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
              <polyline points="22 4 12 14.01 9 11.01"></polyline>
            </svg>
          </div>
          <div class="recommendation-text">{{ rec }}</div>
        </div>
      </div>
    </div>

    <!-- General Tips Section -->
    <div class="tips-section">
      <h4>🎯 General Optimization Tips</h4>
      <div class="tips-grid">
        <div class="tip-card">
          <div class="tip-number">1</div>
          <div class="tip-content">
            <h5>Add Indexes Strategically</h5>
            <p>Create indexes on columns used in WHERE, JOIN, and ORDER BY clauses. But don't over-index - each index slows down writes.</p>
          </div>
        </div>

        <div class="tip-card">
          <div class="tip-number">2</div>
          <div class="tip-content">
            <h5>Limit Your Results</h5>
            <p>Use LIMIT to fetch only the rows you need. Pagination is your friend for large datasets.</p>
          </div>
        </div>

        <div class="tip-card">
          <div class="tip-number">3</div>
          <div class="tip-content">
            <h5>Select Only What You Need</h5>
            <p>Avoid SELECT *. Only fetch the columns you actually use to reduce data transfer and memory usage.</p>
          </div>
        </div>

        <div class="tip-card">
          <div class="tip-number">4</div>
          <div class="tip-content">
            <h5>Optimize Joins</h5>
            <p>Ensure foreign key columns are indexed. Join on indexed columns for best performance.</p>
          </div>
        </div>

        <div class="tip-card">
          <div class="tip-number">5</div>
          <div class="tip-content">
            <h5>Use Aggregates Wisely</h5>
            <p>For frequently-used aggregations on large datasets, consider materialized views or caching.</p>
          </div>
        </div>

        <div class="tip-card">
          <div class="tip-number">6</div>
          <div class="tip-content">
            <h5>Monitor and Iterate</h5>
            <p>Use this tool regularly to analyze your queries. Small optimizations add up to big performance gains!</p>
          </div>
        </div>
      </div>
    </div>

    <div v-if="analysis.issues.length === 0 && analysis.recommendations.length === 0" class="success-message">
      <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
        <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
        <polyline points="22 4 12 14.01 9 11.01"></polyline>
      </svg>
      <h4>✨ Excellent! No Issues Detected</h4>
      <p>Your query appears to be well-optimized with efficient execution patterns.</p>
      <p class="success-detail">Keep monitoring your queries as your data grows to ensure continued performance.</p>
    </div>
  </div>
</template>

<script setup>
defineProps({
  analysis: {
    type: Object,
    required: true
  }
})

function getTimeClass(time) {
  if (time > 200) return 'metric-danger'
  if (time > 100) return 'metric-warning'
  return 'metric-success'
}

function getTimeDescription(time) {
  if (time < 50) return 'Excellent performance'
  if (time < 100) return 'Very good performance'
  if (time < 200) return 'Good performance'
  if (time < 500) return 'Needs optimization'
  return 'Slow - requires immediate attention'
}
</script>

<style scoped>
.performance-analysis {
  padding: 20px;
}

.help-section,
.metrics-section,
.issues-section,
.recommendations-section,
.tips-section {
  margin-bottom: 32px;
}

h4 {
  margin: 0 0 16px 0;
  color: #111827;
  font-size: 18px;
  font-weight: 600;
}

h5 {
  margin: 0 0 8px 0;
  color: #374151;
  font-size: 14px;
  font-weight: 600;
}

.section-description {
  margin: -8px 0 16px 0;
  color: #6b7280;
  font-size: 14px;
}

/* Help Section */
.help-section {
  background: linear-gradient(135deg, #f0f9ff 0%, #e0f2fe 100%);
  padding: 24px;
  border-radius: 12px;
  border: 1px solid #bae6fd;
}

.help-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 16px;
  margin-top: 16px;
}

.help-card {
  background: white;
  padding: 16px;
  border-radius: 8px;
  border: 1px solid #e0f2fe;
  transition: all 0.2s;
}

.help-card:hover {
  box-shadow: 0 4px 12px rgba(59, 130, 246, 0.1);
  transform: translateY(-2px);
}

.help-icon {
  font-size: 24px;
  margin-bottom: 8px;
}

.help-content p {
  margin: 8px 0;
  color: #4b5563;
  font-size: 13px;
  line-height: 1.6;
}

.help-content ul {
  margin: 8px 0;
  padding-left: 20px;
  font-size: 13px;
  color: #4b5563;
}

.help-content ul li {
  margin: 4px 0;
}

.help-content strong {
  color: #1f2937;
}

.metric-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
  gap: 16px;
}

.metric-card {
  display: flex;
  gap: 16px;
  padding: 20px;
  background: #ffffff;
  border: 1px solid #e5e7eb;
  border-radius: 8px;
  transition: all 0.2s;
}

.metric-card:hover {
  box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
  transform: translateY(-2px);
}

.metric-icon {
  width: 48px;
  height: 48px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.metric-success {
  background: #d1fae5;
  color: #10b981;
}

.metric-warning {
  background: #fed7aa;
  color: #f59e0b;
}

.metric-danger {
  background: #fecaca;
  color: #ef4444;
}

.metric-neutral {
  background: #e0e7ff;
  color: #6366f1;
}

.metric-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.metric-content label {
  font-size: 13px;
  color: #6b7280;
  font-weight: 500;
  display: flex;
  align-items: center;
  gap: 6px;
}

.metric-help {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 16px;
  height: 16px;
  background: #e5e7eb;
  color: #6b7280;
  border-radius: 50%;
  font-size: 11px;
  font-weight: 600;
  cursor: help;
  transition: all 0.2s;
}

.metric-help:hover {
  background: #3b82f6;
  color: white;
}

.metric-content span {
  font-size: 24px;
  font-weight: 700;
  color: #111827;
}

.metric-description {
  font-size: 12px;
  color: #9ca3af;
  margin-top: 4px;
}

.issues-list,
.recommendations-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.issue-card {
  display: flex;
  gap: 12px;
  padding: 16px;
  border-radius: 8px;
  border-left: 4px solid;
}

.issue-high {
  background: #fef2f2;
  border-left-color: #ef4444;
}

.issue-medium {
  background: #fffbeb;
  border-left-color: #f59e0b;
}

.issue-low {
  background: #f0fdf4;
  border-left-color: #10b981;
}

.issue-icon {
  flex-shrink: 0;
}

.issue-high .issue-icon {
  color: #ef4444;
}

.issue-medium .issue-icon {
  color: #f59e0b;
}

.issue-low .issue-icon {
  color: #10b981;
}

.issue-content {
  flex: 1;
}

.issue-severity {
  font-size: 12px;
  font-weight: 700;
  margin-bottom: 4px;
  letter-spacing: 0.5px;
}

.issue-high .issue-severity {
  color: #ef4444;
}

.issue-medium .issue-severity {
  color: #f59e0b;
}

.issue-low .issue-severity {
  color: #10b981;
}

.issue-message {
  color: #374151;
  font-size: 14px;
  line-height: 1.5;
}

.recommendation-card {
  display: flex;
  gap: 12px;
  padding: 16px;
  background: #eff6ff;
  border-left: 4px solid #3b82f6;
  border-radius: 8px;
}

.recommendation-icon {
  flex-shrink: 0;
  color: #3b82f6;
}

.recommendation-text {
  color: #1e40af;
  font-size: 14px;
  line-height: 1.6;
}

.success-message {
  text-align: center;
  padding: 48px 24px;
  background: #f0fdf4;
  border-radius: 12px;
  border: 2px dashed #10b981;
}

.success-message svg {
  color: #10b981;
  margin-bottom: 16px;
}

.success-message h4 {
  color: #065f46;
  margin-bottom: 8px;
}

.success-message p {
  color: #047857;
  margin: 8px 0;
}

.success-detail {
  font-size: 13px;
  color: #059669;
}

/* Tips Section */
.tips-section {
  background: #fefce8;
  padding: 24px;
  border-radius: 12px;
  border: 1px solid #fde047;
}

.tips-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 16px;
  margin-top: 16px;
}

.tip-card {
  display: flex;
  gap: 16px;
  background: white;
  padding: 16px;
  border-radius: 8px;
  border: 1px solid #fef08a;
  transition: all 0.2s;
}

.tip-card:hover {
  box-shadow: 0 4px 12px rgba(234, 179, 8, 0.1);
  transform: translateY(-2px);
}

.tip-number {
  flex-shrink: 0;
  width: 32px;
  height: 32px;
  background: linear-gradient(135deg, #fbbf24 0%, #f59e0b 100%);
  color: white;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 700;
  font-size: 14px;
}

.tip-content h5 {
  color: #78350f;
  margin-bottom: 6px;
}

.tip-content p {
  color: #92400e;
  font-size: 13px;
  line-height: 1.6;
  margin: 0;
}
</style>

