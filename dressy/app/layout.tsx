import './globals.css'
export const metadata = { title: 'DRESSY', description: 'Digital Recommendation and Smart Style for You' }
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <html lang="id"><body><main>{children}</main></body></html>
}
