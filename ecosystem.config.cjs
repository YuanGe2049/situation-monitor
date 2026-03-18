/**
 * PM2 配置文件
 * 用于管理 Situation Monitor 后台服务
 */

module.exports = {
  apps: [
    {
      name: 'situation-monitor',
      script: 'node_modules/.bin/vite',
      args: 'preview --outDir build --port 4173 --host 0.0.0.0',
      cwd: '/opt/situation-monitor',
      
      // 运行配置
      instances: 1,
      exec_mode: 'fork',
      
      // 自动重启
      autorestart: true,
      max_restarts: 5,
      min_uptime: '10s',
      
      // 内存限制
      max_memory_restart: '512M',
      
      // 日志配置
      log_file: '/opt/situation-monitor/logs/combined.log',
      out_file: '/opt/situation-monitor/logs/out.log',
      error_file: '/opt/situation-monitor/logs/error.log',
      log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
      
      // 环境变量
      env: {
        NODE_ENV: 'production',
        PORT: 4173
      },
      
      // 监控
      watch: false,
      
      // 优雅关闭
      kill_timeout: 5000,
      listen_timeout: 3000,
      
      // 重启延迟
      restart_delay: 3000
    }
  ]
};
