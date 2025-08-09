addEventListener('fetch', event => {
  event.respondWith(handleRequest(event.request))
})

const rateLimitStore = new Map()

async function handleRequest(request) {
  const corsResponse = handleCors(request)
  if (corsResponse) return corsResponse
  
  const url = new URL(request.url)
  const path = url.pathname
  
  try {
    if (path === '/') {
      return await handleRoot()
    } else if (path === '/health') {
      return await handleHealth()
    } else if (path === '/feedback') {
      return await handleFeedback(request)
    } else {
      return setCorsHeaders(new Response(JSON.stringify({ 
        error: 'Not found' 
      }), { 
        status: 404,
        headers: { 'Content-Type': 'application/json' }
      }))
    }
  } catch (error) {
    console.error('Worker error:', error)
    return setCorsHeaders(new Response(JSON.stringify({ 
      error: 'Internal server error',
      message: error.message 
    }), { 
      status: 500,
      headers: { 'Content-Type': 'application/json' }
    }))
  }
}

async function handleRoot() {
  return setCorsHeaders(new Response(JSON.stringify({ 
    message: 'Sculpty Feedback Service is running!',
    status: 'ready'
  }), {
    headers: { 'Content-Type': 'application/json' }
  }))
}

async function handleHealth() {
  return setCorsHeaders(new Response(JSON.stringify({ 
    status: 'healthy',
    emailConfigured: !!(RESEND_API_KEY && FEEDBACK_EMAIL)
  }), {
    headers: { 'Content-Type': 'application/json' }
  }))
}

async function handleFeedback(request) {
  if (request.method !== 'POST') {
    return setCorsHeaders(new Response(JSON.stringify({ 
      error: 'Method not allowed' 
    }), { 
      status: 405,
      headers: { 'Content-Type': 'application/json' }
    }))
  }

  try {
    const clientIP = request.headers.get('CF-Connecting-IP') || 'unknown'
    const rateLimitResult = checkRateLimit(clientIP)
    
    if (!rateLimitResult.allowed) {
      return setCorsHeaders(new Response(JSON.stringify({ 
        error: rateLimitResult.message
      }), { 
        status: 429,
        headers: { 'Content-Type': 'application/json' }
      }))
    }

    const contentType = request.headers.get('Content-Type')
    if (!contentType || !contentType.includes('application/json')) {
      return setCorsHeaders(new Response(JSON.stringify({ 
        error: 'Content-Type must be application/json' 
      }), { 
        status: 400,
        headers: { 'Content-Type': 'application/json' }
      }))
    }

    const feedbackData = await request.json()
    
    const validation = validateFeedback(feedbackData)
    if (!validation.valid) {
      return setCorsHeaders(new Response(JSON.stringify({ 
        error: validation.error 
      }), { 
        status: 400,
        headers: { 'Content-Type': 'application/json' }
      }))
    }

    const sanitizedData = sanitizeFeedback(feedbackData, clientIP)
    
    await sendFeedbackEmail(sanitizedData)
    
    updateRateLimit(clientIP)
    
    console.log(`Feedback sent: ${sanitizedData.type} from app ${sanitizedData.appVersion}`)
    
    return setCorsHeaders(new Response(JSON.stringify({ 
      success: true, 
      message: 'Feedback received successfully' 
    }), {
      headers: { 'Content-Type': 'application/json' }
    }))

  } catch (error) {
    console.error('Feedback error:', error)
    return setCorsHeaders(new Response(JSON.stringify({ 
      error: 'Failed to send feedback',
      message: error.message 
    }), { 
      status: 500,
      headers: { 'Content-Type': 'application/json' }
    }))
  }
}

function checkRateLimit(clientIP) {
  const now = Date.now()
  const minuteWindow = 60 * 1000
  const dayWindow = 24 * 60 * 60 * 1000
  
  if (!rateLimitStore.has(clientIP)) {
    rateLimitStore.set(clientIP, {
      minuteSubmissions: [],
      daySubmissions: []
    })
  }
  
  const limits = rateLimitStore.get(clientIP)
  
  limits.minuteSubmissions = limits.minuteSubmissions.filter(time => now - time < minuteWindow)
  limits.daySubmissions = limits.daySubmissions.filter(time => now - time < dayWindow)
  
  if (limits.minuteSubmissions.length >= 1) {
    return { allowed: false, message: 'Too many feedback submissions. Please try again in a minute.' }
  }
  
  if (limits.daySubmissions.length >= 10) {
    return { allowed: false, message: 'Daily feedback limit reached. Please try again tomorrow.' }
  }
  
  return { allowed: true }
}

function updateRateLimit(clientIP) {
  const now = Date.now()
  const limits = rateLimitStore.get(clientIP)
  
  limits.minuteSubmissions.push(now)
  limits.daySubmissions.push(now)
  
  rateLimitStore.set(clientIP, limits)
}

function validateFeedback(data) {
  if (!data.message || typeof data.message !== 'string' || data.message.trim().length === 0) {
    return { valid: false, error: 'Message is required' }
  }
  
  if (data.message.length > 2000) {
    return { valid: false, error: 'Message too long (max 2000 characters)' }
  }
  
  if (!data.type || typeof data.type !== 'string') {
    return { valid: false, error: 'Feedback type is required' }
  }
  
  const validTypes = ['Bug Report', 'Feature Request', 'General Feedback', 'Other']
  if (!validTypes.includes(data.type)) {
    return { valid: false, error: 'Invalid feedback type' }
  }
  
  if (!data.appVersion || !data.buildNumber) {
    return { valid: false, error: 'App version information is required' }
  }
  
  if (data.name && data.name.length > 100) {
    return { valid: false, error: 'Name too long (max 100 characters)' }
  }
  
  if (data.email && !isValidEmail(data.email)) {
    return { valid: false, error: 'Invalid email format' }
  }
  
  return { valid: true }
}

function sanitizeFeedback(data, clientIP) {
  return {
    id: generateUniqueId(),
    name: data.name ? data.name.trim() : null,
    email: data.email ? data.email.trim().toLowerCase() : null,
    type: data.type,
    message: data.message.trim(),
    appVersion: data.appVersion,
    buildNumber: data.buildNumber,
    deviceInfo: {
      model: data.deviceInfo?.model || 'Unknown',
      systemVersion: data.deviceInfo?.systemVersion || 'Unknown'
    },
    metadata: {
      submittedAt: new Date().toISOString(),
      userAgent: data.deviceInfo?.appVersion || 'Unknown',
      clientIPHash: hashIPSync(clientIP)
    }
  }
}

async function sendFeedbackEmail(feedbackData) {
  const resendApiKey = RESEND_API_KEY
  const feedbackEmail = FEEDBACK_EMAIL
  
  if (!resendApiKey || !feedbackEmail) {
    throw new Error('Email configuration missing')
  }
  
  const isHighPriority = feedbackData.type === 'Bug Report'
  const subject = `[Sculpty Feedback] ${feedbackData.type}`
  
  const emailPayload = {
    from: FROM_EMAIL || 'feedback@sculpty.app',
    to: [feedbackEmail],
    subject: subject,
    html: generateEmailBody(feedbackData),
    headers: {
      'X-Priority': isHighPriority ? '1' : '3',
      'Importance': isHighPriority ? 'high' : 'normal'
    }
  }
  
  if (feedbackData.email) {
    emailPayload.reply_to = [feedbackData.email]
  }
  
  const response = await fetch('https://api.resend.com/emails', {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${resendApiKey}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify(emailPayload)
  })
  
  if (!response.ok) {
    const errorData = await response.text()
    throw new Error(`Email send failed: ${response.status} - ${errorData}`)
  }
  
  return await response.json()
}

function generateEmailBody(feedbackData) {
  const submittedDate = new Date(feedbackData.metadata.submittedAt).toLocaleString()
  
  return `
    <!DOCTYPE html>
    <html>
    <head>
      <style>
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; margin: 0; padding: 20px; background-color: #f5f5f5; }
        .container { max-width: 600px; margin: 0 auto; background: white; border-radius: 8px; padding: 30px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .header { border-bottom: 2px solid #007AFF; padding-bottom: 20px; margin-bottom: 30px; }
        .header h1 { color: #007AFF; margin: 0; font-size: 24px; }
        .header .type { color: #666; font-size: 16px; margin: 5px 0 0 0; }
        .section { margin: 25px 0; }
        .section h3 { color: #333; margin: 0 0 10px 0; font-size: 16px; }
        .message { background: #f8f9fa; padding: 20px; border-radius: 6px; border-left: 4px solid #007AFF; line-height: 1.5; }
        .info-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; margin: 20px 0; }
        .info-item { background: #f8f9fa; padding: 15px; border-radius: 6px; }
        .info-item strong { color: #333; display: block; margin-bottom: 5px; }
        .priority-high { border-left: 4px solid #FF3B30; }
        .footer { margin-top: 30px; padding-top: 20px; border-top: 1px solid #eee; color: #666; font-size: 14px; }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="header">
          <h1>Sculpty Feedback</h1>
          <p class="type">${feedbackData.type}</p>
        </div>
        
        ${feedbackData.name || feedbackData.email ? `
        <div class="section">
          <h3>User Information</h3>
          <div class="info-grid">
            ${feedbackData.name ? `
            <div class="info-item">
              <strong>Name</strong>
              ${feedbackData.name}
            </div>
            ` : ''}
            ${feedbackData.email ? `
            <div class="info-item">
              <strong>Email</strong>
              <a href="mailto:${feedbackData.email}">${feedbackData.email}</a>
            </div>
            ` : ''}
          </div>
        </div>
        ` : ''}
        
        <div class="section">
          <h3>Message</h3>
          <div class="message ${feedbackData.type === 'Bug Report' ? 'priority-high' : ''}">
            ${feedbackData.message}
          </div>
        </div>
        
        <div class="section">
          <h3>Technical Information</h3>
          <div class="info-grid">
            <div class="info-item">
              <strong>App Version</strong>
              ${feedbackData.appVersion} (${feedbackData.buildNumber})
            </div>
            <div class="info-item">
              <strong>Device</strong>
              ${feedbackData.deviceInfo.model}
            </div>
            <div class="info-item">
              <strong>iOS Version</strong>
              ${feedbackData.deviceInfo.systemVersion}
            </div>
            <div class="info-item">
              <strong>Submitted At</strong>
              ${submittedDate}
            </div>
          </div>
        </div>
        
        <div class="footer">
          <p><strong>Feedback ID:</strong> ${feedbackData.id}</p>
          <p>This feedback was submitted through the Sculpty iOS app.</p>
        </div>
      </div>
    </body>
    </html>
  `
}

function setCorsHeaders(response) {
  response.headers.set('Access-Control-Allow-Origin', '*')
  response.headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
  response.headers.set('Access-Control-Allow-Headers', 'Content-Type')
  return response
}

function handleCors(request) {
  if (request.method === 'OPTIONS') {
    return setCorsHeaders(new Response(null, { status: 200 }))
  }
  return null
}

function generateUniqueId() {
  return crypto.randomUUID().replace(/-/g, '').substring(0, 16)
}

function hashIPSync(ip) {
  if (!ip || ip === 'unknown') return null
  
  const salt = IP_SALT || 'default-salt'
  const combined = ip + salt
  
  let hash = 0
  for (let i = 0; i < combined.length; i++) {
    const char = combined.charCodeAt(i)
    hash = ((hash << 5) - hash) + char
    hash = hash & hash // Convert to 32-bit integer
  }
  
  return Math.abs(hash).toString(16).padStart(8, '0').substring(0, 8)
}

function isValidEmail(email) {
  const emailRegex = /^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$/i
  return emailRegex.test(email)
}
