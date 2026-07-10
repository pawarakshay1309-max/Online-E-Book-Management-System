<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    String error = request.getParameter("error");
    String success = request.getParameter("success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Online EBook Manager</title>
    <link rel="stylesheet" href="css/style.css">
    <script>
        function validateLoginForm() {
            var email = document.getElementById("email").value;
            var password = document.getElementById("password").value;
            var errorDiv = document.getElementById("form-error");
            
            errorDiv.innerHTML = "";
            errorDiv.style.display = "none";
            
            if (email.trim() === "") {
                errorDiv.innerHTML = "Please enter your email address";
                errorDiv.style.display = "block";
                return false;
            }
            
            var emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            if (!emailPattern.test(email)) {
                errorDiv.innerHTML = "Please enter a valid email address";
                errorDiv.style.display = "block";
                return false;
            }
            
            if (password.trim() === "") {
                errorDiv.innerHTML = "Please enter your password";
                errorDiv.style.display = "block";
                return false;
            }
            
            return true;
        }
    </script>
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <h1>📚 Online EBook Manager</h1>
            </div>
            <nav class="nav">
                <a href="index.jsp">Home</a>
                <a href="login.jsp" class="active">Login</a>
                <a href="register.jsp">Register</a>
            </nav>
        </header>

        <div class="form-container">
            <h2 class="form-title">Login to Your Account</h2>
            
            <% if("invalid".equals(error)) { %>
                <div style="background: #fed7d7; color: #e53e3e; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
                    Invalid email or password. Please try again.
                </div>
            <% } %>
            
            <% if("registered".equals(success)) { %>
                <div style="background: #c6f6d5; color: #38a169; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
                    Registration successful! Please login with your credentials.
                </div>
            <% } %>
            
            <div id="form-error" style="background: #fed7d7; color: #e53e3e; padding: 15px; border-radius: 5px; margin-bottom: 20px; display: none;"></div>
            
            <form action="login.jsp" method="POST" onsubmit="return validateLoginForm()">
                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="Enter your email" required>
                </div>
                
                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" class="form-control" placeholder="Enter your password" required>
                </div>
                
                <button type="submit" class="btn btn-primary" style="width: 100%;">Login</button>
            </form>
            
            <p style="text-align: center; margin-top: 20px; color: #666;">
                Don't have an account? <a href="register.jsp" style="color: #667eea;">Register here</a>
            </p>
        </div>
    </div>
    
    <%
        if(request.getMethod().equals("POST")) {
            // FIXED: Use proper capitalization (String, not string)
            String email = request.getParameter("email");
            String password = request.getParameter("password");
            
            // FIXED: Use proper capitalization (Connection, PreparedStatement, ResultSet)
            Connection conn = null;
            PreparedStatement pstmt = null;
            ResultSet rs = null;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                
                // FIXED: Properly separated prepareStatement and setString
                pstmt = conn.prepareStatement("SELECT * FROM users WHERE email=? AND password=?");
                pstmt.setString(1, email);
                pstmt.setString(2, password);
                
                rs = pstmt.executeQuery();
                
                if(rs.next()) {
                    // FIXED: Use getInt for id (not getString)
                    session.setAttribute("userId", rs.getInt("id"));
                    
                    // FIXED: Use "userName" to match other files
                    session.setAttribute("userName", rs.getString("fullname"));
                    
                    session.setAttribute("userEmail", rs.getString("email"));
                    session.setAttribute("userRole", rs.getString("role"));
                    session.setAttribute("subscriptionPlan", rs.getString("subscription_plan"));
                    
                    if("admin".equals(rs.getString("role"))) {
                        response.sendRedirect("adminDashboard.jsp");
                    } else {
                        // FIXED: Added else block for regular users
                        response.sendRedirect("userDashboard.jsp");
                    }
                } else {
                    response.sendRedirect("login.jsp?error=invalid");
                }
            } catch(Exception e) {
                e.printStackTrace();
                response.sendRedirect("error.jsp");
            } finally {
                // FIXED: Added resource cleanup
                if(rs != null) try { rs.close(); } catch(Exception e) {}
                if(pstmt != null) try { pstmt.close(); } catch(Exception e) {}
                if(conn != null) try { conn.close(); } catch(Exception e) {}
            }
        }
    %>
</body>
</html>