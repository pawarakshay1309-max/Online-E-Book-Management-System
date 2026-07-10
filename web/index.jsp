<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // Database connection for stats
    int bookCount = 0;
    int userCount = 0;
    int categoryCount = 0;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
        
        Statement stmt = conn.createStatement();
        ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM books");
        if(rs.next()) bookCount = rs.getInt(1);
        
        rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE role='user'");
        if(rs.next()) userCount = rs.getInt(1);
        
        rs = stmt.executeQuery("SELECT COUNT(DISTINCT category) FROM books");
        if(rs.next()) categoryCount = rs.getInt(1);
        
        conn.close();
    } catch(Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Online EBook Manager - Your Digital Library</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <!-- Header -->
        <header class="header">
            <div class="logo">
                <h1>📚 Online EBook Manager</h1>
            </div>
            <nav class="nav">
                <a href="index.jsp" class="active">Home</a>
                <a href="login.jsp">Login</a>
                <a href="register.jsp">Register</a>
            </nav>
        </header>

        <!-- Hero Section -->
        <section class="hero">
            <h1>Welcome to Your Digital Library</h1>
            <p>Discover thousands of eBooks, read anytime, anywhere. Subscribe to our premium plans and get unlimited access to the world's best books.</p>
            <div>
                <a href="register.jsp" class="btn btn-primary">Get Started Free</a>
                <a href="login.jsp" class="btn btn-secondary">Login</a>
            </div>
        </section>

        <!-- Stats Section -->
        <section class="stats-grid">
            <div class="stat-card">
                <h3><%= bookCount %>+</h3>
                <p>eBooks Available</p>
            </div>
            <div class="stat-card">
                <h3><%= userCount %>+</h3>
                <p>Happy Readers</p>
            </div>
            <div class="stat-card">
                <h3><%= categoryCount %>+</h3>
                <p>Categories</p>
            </div>
            <div class="stat-card">
                <h3>24/7</h3>
                <p>Support</p>
            </div>
        </section>

        <!-- Features Section -->
        <section class="features">
            <div class="feature-card">
                <h3>📱 Read Anywhere</h3>
                <p>Access your library from any device - desktop, tablet, or mobile. Your books follow you everywhere.</p>
            </div>
            <div class="feature-card">
                <h3>⚡ Fast & Secure</h3>
                <p>Quick access to your books with secure authentication and data protection.</p>
            </div>
            <div class="feature-card">
                <h3>🎯 Personalized</h3>
                <p>Get book recommendations based on your reading history and preferences.</p>
            </div>
            <div class="feature-card">
                <h3>💬 24/7 Support</h3>
                <p>Our support team is always here to help you with any questions or issues.</p>
            </div>
        </section>

        <!-- CTA Section -->
        <section style="text-align: center; margin: 50px 0;">
            <h2 style="color: white; margin-bottom: 20px;">Ready to Start Your Reading Journey?</h2>
            <p style="color: rgba(255,255,255,0.9); margin-bottom: 30px;">Join thousands of readers who are already enjoying our digital library!</p>
            <a href="register.jsp" class="btn btn-primary" style="font-size: 18px; padding: 15px 40px;">Create Free Account →</a>
        </section>

        <!-- Footer -->
        <footer class="footer">
            <p>&copy; Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>