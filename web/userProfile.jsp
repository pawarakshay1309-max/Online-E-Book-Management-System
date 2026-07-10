<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    Integer userId = (Integer)session.getAttribute("userId");
    String userName = (String)session.getAttribute("userName");
    String userEmail = (String)session.getAttribute("userEmail");
    String subscriptionPlan = (String)session.getAttribute("subscriptionPlan");
    
    // Handle profile update
    if(request.getMethod().equals("POST")) {
        String fullname = request.getParameter("fullname");
        String password = request.getParameter("password");
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
            
            if(password != null && !password.trim().isEmpty()) {
                PreparedStatement pstmt = conn.prepareStatement("UPDATE users SET fullname=?, password=? WHERE id=?");
                pstmt.setString(1, fullname);
                pstmt.setString(2, password);
                pstmt.setInt(3, userId);
                pstmt.executeUpdate();
            } else {
                PreparedStatement pstmt = conn.prepareStatement("UPDATE users SET fullname=? WHERE id=?");
                pstmt.setString(1, fullname);
                pstmt.setInt(2, userId);
                pstmt.executeUpdate();
            }
            
            session.setAttribute("userName", fullname);
            
            conn.close();
            response.sendRedirect("userProfile.jsp?updated=true");
        } catch(Exception e) {
            e.printStackTrace();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile - Online EBook Manager</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <h1>📚 Online EBook Manager</h1>
            </div>
            <nav class="nav">
                <a href="userDashboard.jsp">Dashboard</a>
                <a href="userBooks.jsp">Browse Books</a>
                <a href="userSubscribe.jsp">Subscription</a>
                <a href="userProfile.jsp" class="active">Profile</a>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <% if("true".equals(request.getParameter("updated"))) { %>
            <div style="background: #c6f6d5; color: #38a169; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
                Profile updated successfully!
            </div>
        <% } %>

        <div class="form-container" style="max-width: 600px;">
            <h2 class="form-title">My Profile</h2>
            
            <form method="POST">
                <div class="form-group">
                    <label for="fullname">Full Name</label>
                    <input type="text" id="fullname" name="fullname" class="form-control" value="<%= userName %>" required>
                </div>
                
                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" value="<%= userEmail %>" readonly disabled style="background: #f7fafc;">
                    <small style="color: #666;">Email cannot be changed</small>
                </div>
                
                <div class="form-group">
                    <label for="password">New Password (leave blank to keep current)</label>
                    <input type="password" id="password" name="password" class="form-control" placeholder="Enter new password">
                </div>
                
                <div class="form-group">
                    <label>Subscription Plan</label>
                    <input type="text" class="form-control" value="<%= subscriptionPlan.toUpperCase() %>" readonly disabled style="background: #f7fafc;">
                </div>
                
                <button type="submit" class="btn btn-primary" style="width: 100%;">Update Profile</button>
            </form>
        </div>

        <!-- Reading Statistics -->
        <div style="margin-top: 30px;">
            <h3 style="color: white; margin-bottom: 20px;">Reading Statistics</h3>
            <div class="stats-grid">
                <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                        
                        // Books read count
                        PreparedStatement pstmt = conn.prepareStatement("SELECT COUNT(*) FROM reading_history WHERE user_id=?");
                        pstmt.setInt(1, userId);
                        ResultSet rs = pstmt.executeQuery();
                        int booksRead = 0;
                        if(rs.next()) booksRead = rs.getInt(1);
                        
                        // Total pages read
                        pstmt = conn.prepareStatement("SELECT SUM(last_page) FROM reading_history WHERE user_id=?");
                        pstmt.setInt(1, userId);
                        rs = pstmt.executeQuery();
                        int pagesRead = 0;
                        if(rs.next()) pagesRead = rs.getInt(1);
                        
                        conn.close();
                %>
                <div class="stat-card">
                    <h3><%= booksRead %></h3>
                    <p>Books Read</p>
                </div>
                <div class="stat-card">
                    <h3><%= pagesRead %></h3>
                    <p>Pages Read</p>
                </div>
                <div class="stat-card">
                    <h3><%= subscriptionPlan.toUpperCase() %></h3>
                    <p>Current Plan</p>
                </div>
                <%
                    } catch(Exception e) {
                        e.printStackTrace();
                    }
                %>
            </div>
        </div>

        <footer class="footer">
            <p>&copy; Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>