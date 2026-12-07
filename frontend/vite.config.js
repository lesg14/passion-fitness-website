import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
	plugins: [react()],
	server: {
		proxy: {
			'/api': 'http://127.0.0.1:8000',
			'/admin': 'http://127.0.0.1:8000',
		},
	},
	build: {
		outDir: 'dist',
		sourcemap: false,
		rollupOptions: {
			output: {
				manualChunks: {
					'vendor': ['react', 'react-dom'],
					'charts': ['recharts'],
					'icons': ['lucide-react'],
				},
			},
		},
	},
	define: {
		'process.env.VITE_API_URL': JSON.stringify(
			process.env.VITE_API_URL || 'http://localhost:8000'
		),
	},
});