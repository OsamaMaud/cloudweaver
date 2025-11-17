const jwt = require('jsonwebtoken');
const crypto = require('crypto');

class JWTAuth {
  constructor(secret, expiresIn = '24h') {
    this.secret = secret || process.env.JWT_SECRET;
    this.expiresIn = expiresIn;
  }

  generate(payload) {
    if (!this.secret) {
      throw new Error('JWT_SECRET is not defined');
    }
    
    return jwt.sign(payload, this.secret, { expiresIn: this.expiresIn });
  }

  verify(token) {
    try {
      return jwt.verify(token, this.secret);
    } catch (error) {
      throw new Error(`Token verification failed: ${error.message}`);
    }
  }

  decode(token) {
    return jwt.decode(token);
  }
}

class OAuthConfig {
  constructor(provider, clientId, clientSecret, redirectUri) {
    this.provider = provider; // 'google', 'github', 'microsoft'
    this.clientId = clientId;
    this.clientSecret = clientSecret;
    this.redirectUri = redirectUri;
  }

  getAuthUrl(state) {
    const authUrls = {
      google: `https://accounts.google.com/o/oauth2/v2/auth?client_id=${this.clientId}&response_type=code&scope=openid email profile&redirect_uri=${this.redirectUri}&state=${state}`,
      github: `https://github.com/login/oauth/authorize?client_id=${this.clientId}&scope=user:email&redirect_uri=${this.redirectUri}&state=${state}`,
      microsoft: `https://login.microsoftonline.com/common/oauth2/v2.0/authorize?client_id=${this.clientId}&response_type=code&scope=openid email profile&redirect_uri=${this.redirectUri}&state=${state}`
    };
    
    return authUrls[this.provider] || null;
  }

  generateState() {
    return crypto.randomBytes(16).toString('hex');
  }
}

module.exports = {
  JWTAuth,
  OAuthConfig
};
