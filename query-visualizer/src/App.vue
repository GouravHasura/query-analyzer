<template>
  <div class="app">
    <header class="header">
      <div class="header-content">
        <div class="header-text">
          <h1>Hasura Query Performance Analyzer</h1>
          <p>Analyze and visualize GraphQL query execution plans with advanced insights</p>
        </div>
      </div>
    </header>

    <main class="container">
      <section class="card config-card">
        <div class="card-header">
          <h2>Configuration</h2>
          <span class="card-subtitle">Configure your Hasura endpoint and authentication</span>
        </div>
        
        <div class="form-group">
          <label for="endpoint">Hasura Endpoint</label>
          <input
            id="endpoint"
            v-model="config.endpoint"
            type="text"
            placeholder="http://localhost:8080"
            class="input"
          />
          <small>The URL where your Hasura instance is running (CORS must be enabled)</small>
        </div>

        <div class="form-group">
          <label>Headers</label>
          <div v-for="(header, index) in config.headers" :key="index" class="header-row">
            <input
              v-model="header.name"
              type="text"
              placeholder="Header name"
              class="input input-small"
            />
            <input
              v-model="header.value"
              type="text"
              placeholder="Header value"
              class="input input-flex"
            />
            <button
              v-if="config.headers.length > 1"
              @click="removeHeader(index)"
              class="btn btn-danger btn-small"
              type="button"
            >
              Remove
            </button>
          </div>
          <button @click="addHeader" class="btn btn-secondary" type="button">
            Add Header
          </button>
        </div>

        <div class="form-group">
          <label for="query">GraphQL Query</label>
          <textarea
            id="query"
            v-model="config.query"
            rows="8"
            placeholder="query MyQuery { users(limit: 10) { id name email } }"
            class="textarea"
          ></textarea>
          <small>Enter your GraphQL query to analyze</small>
        </div>

        <div class="actions">
          <button @click="analyzeQuery" :disabled="loading" class="btn btn-primary">
            <span v-if="loading" class="spinner"></span>
            {{ loading ? 'Analyzing...' : 'Analyze Query' }}
          </button>
          <button @click="clearResults" class="btn btn-secondary" :disabled="loading">
            Clear Results
          </button>
          <button
            v-if="results"
            @click="openDaliboVisualizer"
            class="btn btn-dalibo"
            :disabled="loading"
          >
            Open in Dalibo Visualizer
          </button>
        </div>
      </section>

      <div v-if="error" class="alert alert-error">
        <strong>Error:</strong> <span v-html="error"></span>
      </div>

      <section v-if="results" class="card results-card">
        <div class="card-header">
          <h2>Analysis Results</h2>
          <span class="card-subtitle">Execution plan and performance insights</span>
        </div>

        <div class="tabs">
          <button
            v-for="tab in tabs"
            :key="tab.id"
            @click="activeTab = tab.id"
            :class="['tab', { active: activeTab === tab.id }]"
          >
            <span class="tab-icon">{{ tab.icon }}</span>
            {{ tab.label }}
          </button>
        </div>

        <div class="tab-content">
          <div v-if="activeTab === 'sql'" class="tab-panel">
            <h3>Compiled SQL</h3>
            <pre class="code-block">{{ results.sql }}</pre>
          </div>

          <div v-if="activeTab === 'plan'" class="tab-panel">
            <h3>Execution Plan</h3>
            <div v-if="results.plan" class="plan-container">
              <PlanVisualizer :plan="results.plan" />
            </div>
          </div>

          <div v-if="activeTab === 'analysis'" class="tab-panel">
            <h3>Performance Analysis</h3>
            <PerformanceAnalysis :analysis="results.analysis" />
          </div>

          <div v-if="activeTab === 'json'" class="tab-panel">
            <h3>Raw JSON</h3>
            <pre class="code-block">{{ JSON.stringify(results.rawPlan, null, 2) }}</pre>
          </div>
        </div>
      </section>
    </main>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import PlanVisualizer from './components/PlanVisualizer.vue'
import PerformanceAnalysis from './components/PerformanceAnalysis.vue'

const config = reactive({
  endpoint: 'http://localhost:8080',
  headers: [
    { name: 'x-hasura-admin-secret', value: 'myadminsecretkey' }
  ],
  query: 'query MyQuery {\n  users(limit: 10) {\n    id\n    name\n    email\n  }\n}'
})

const loading = ref(false)
const error = ref(null)
const results = ref(null)
const activeTab = ref('plan')

const tabs = [
  { id: 'plan', label: 'Execution Plan', icon: '📊' },
  { id: 'analysis', label: 'Analysis', icon: '🔍' },
  { id: 'sql', label: 'SQL', icon: '💾' },
  { id: 'json', label: 'Raw JSON', icon: '📄' }
]

function addHeader() {
  config.headers.push({ name: '', value: '' })
}

function removeHeader(index) {
  config.headers.splice(index, 1)
}

function clearResults() {
  results.value = null
  error.value = null
}

async function analyzeQuery() {
  loading.value = true
  error.value = null
  results.value = null

  try {
    const headers = {
      'Content-Type': 'application/json'
    }
    config.headers.forEach(h => {
      if (h.name && h.value) {
        headers[h.name] = h.value
      }
    })

    const explainResponse = await fetch(`${config.endpoint}/v1/graphql/explain`, {
      method: 'POST',
      headers,
      body: JSON.stringify({
        query: {
          query: config.query,
          variables: null
        }
      })
    })

    if (!explainResponse.ok) {
      throw new Error(`HTTP ${explainResponse.status}: ${explainResponse.statusText}`)
    }

    const explainData = await explainResponse.json()
    console.log('Explain response:', explainData)

    let sql = null
    if (Array.isArray(explainData) && explainData.length > 0) {
      sql = explainData[0].sql
    } else if (explainData.sql) {
      sql = explainData.sql
    }

    if (!sql) {
      console.error('Full explain response:', JSON.stringify(explainData, null, 2))
      throw new Error('No SQL returned from explain endpoint. Check browser console for details.')
    }

    const planResponse = await fetch(`${config.endpoint}/v2/query`, {
      method: 'POST',
      headers,
      body: JSON.stringify({
        type: 'run_sql',
        args: {
          source: 'default',
          sql: `EXPLAIN (FORMAT JSON, ANALYZE, VERBOSE, BUFFERS) ${sql}`
        }
      })
    })

    if (!planResponse.ok) {
      throw new Error(`HTTP ${planResponse.status}: ${planResponse.statusText}`)
    }

    const planData = await planResponse.json()
    console.log('Plan response:', planData)

    const planJson = planData.result?.[1]?.[0]
    if (!planJson) {
      console.error('Full plan response:', JSON.stringify(planData, null, 2))
      throw new Error('No execution plan returned. Check browser console for details.')
    }

    const plan = JSON.parse(planJson)[0]

    const analysis = analyzePlan(plan, sql)

    results.value = {
      sql,
      plan,
      rawPlan: plan,
      analysis
    }

    activeTab.value = 'plan'

  } catch (err) {
    console.error('Analysis error:', err)
    let errorMessage = err.message
    
    if (err.message.includes('Failed to fetch') || err.message.includes('NetworkError')) {
      errorMessage += '<br><br><strong>Possible causes:</strong><br>'
      errorMessage += '• CORS is not enabled on your Hasura instance<br>'
      errorMessage += '• Hasura endpoint is not accessible<br>'
      errorMessage += '• Network connectivity issues<br><br>'
      errorMessage += '<strong>Solution:</strong> Add <code>HASURA_GRAPHQL_CORS_DOMAIN=*</code> to your Hasura environment variables'
    }
    
    error.value = errorMessage
  } finally {
    loading.value = false
  }
}

function analyzePlan(plan, sql) {
  const issues = []
  const recommendations = []
  
  const totalCost = plan['Total Cost'] || plan.Plan?.['Total Cost'] || 0
  const executionTime = plan['Execution Time'] || plan.Plan?.['Execution Time'] || 0
  const planningTime = plan['Planning Time'] || 0
  
  if (executionTime > 200) {
    issues.push({
      type: 'slow_query',
      severity: 'high',
      message: `Query execution time (${executionTime.toFixed(2)}ms) exceeds 200ms threshold`
    })
    recommendations.push('Consider adding indexes or optimizing the query')
  }

  const seqScans = findNodesByType(plan.Plan || plan, 'Seq Scan')
  if (seqScans.length > 0) {
    seqScans.forEach(scan => {
      issues.push({
        type: 'seq_scan',
        severity: 'medium',
        message: `Sequential scan on table: ${scan['Relation Name'] || 'unknown'}`
      })
      recommendations.push(`Add index on table: ${scan['Relation Name'] || 'unknown'}`)
    })
  }

  return {
    metrics: {
      totalCost,
      executionTime,
      planningTime,
      rowsReturned: plan['Actual Rows'] || plan.Plan?.['Actual Rows'] || 0
    },
    issues,
    recommendations
  }
}

function findNodesByType(node, type) {
  const results = []

  function traverse(n) {
    if (n['Node Type'] === type) {
      results.push(n)
    }
    if (n.Plans) {
      n.Plans.forEach(traverse)
    }
  }

  traverse(node)
  return results
}

function openDaliboVisualizer() {
  if (!results.value || !results.value.rawPlan) {
    return
  }

  // Store the plan data in localStorage for Dalibo to pick up
  const daliboData = {
    plan: results.value.rawPlan,
    query: config.query,
    sql: results.value.sql
  }

  localStorage.setItem('pev2_plan', JSON.stringify(daliboData))

  // Open the wrapper page which will load dalibo.html and inject the plan data
  window.open('/dalibo-wrapper.html', 'dalibo_visualizer')
}
</script>

