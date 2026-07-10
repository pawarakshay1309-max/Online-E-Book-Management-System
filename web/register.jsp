<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - Online EBook Manager</title>
    <link rel="stylesheet" href="css/style.css">
    <script>
        function validateRegisterForm() {
            var fullname = document.getElementById("fullname").value;
            var email = document.getElementById("email").value;
            var password = document.getElementById("password").value;
            var confirmPassword = document.getElementById("confirmPassword").value;
            var errorDiv = document.getElementById("form-error");
            
            errorDiv.innerHTML = "";
            errorDiv.style.display = "none";
            
            if (fullname.trim().length < 3) {
                errorDiv.innerHTML = "Full name must be at least 3 characters long";
                errorDiv.style.display = "block";
                return false;
            }
            
            var emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            if (!emailPattern.test(email)) {
                errorDiv.innerHTML = "Please enter a valid email address";
                errorDiv.style.display = "block";
                return false;
            }
            
            if (password.length < 6) {
                errorDiv.innerHTML = "Password must be at least 6 characters long";
                errorDiv.style.display = "block";
                return false;
            }
            
            if (password !== confirmPassword) {
                errorDiv.innerHTML = "Passwords do not match";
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
                <a href="login.jsp">Login</a>
                <a href="register.jsp" class="active">Register</a>
            </nav>
        </header>

        <div class="form-container">
            <h2 class="form-title">Create Your Account</h2>
            
            <div id="form-error" style="background: #fed7d7; color: #e53e3e; padding: 15px; border-radius: 5px; margin-bottom: 20px; display: none;"></div>
            
            <form action="register.jsp" method="POST" onsubmit="return validateRegisterForm()">
                <div class="form-group">
                    <label for="fullname">Full Name</label>
                    <input type="text" id="fullname" name="fullname" class="form-control" placeholder="Enter your full name" required>
                </div>
                
                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="Enter your email" required>
                </div>
                
                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" class="form-control" placeholder="Enter your password" required>
                </div>
                
                <div class="form-group">
                    <label for="confirmPassword">Confirm Password</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" placeholder="Confirm your password" required>
                </div>
                
                <button type="submit" class="btn btn-primary" style="width: 100%;">Register</button>
            </form>
            
            <p style="text-align: center; margin-top: 20px; color: #666;">
                Already have an account? <a href="login.jsp" style="color: #667eea;">Login here</a>
            </p>
        </div>
    </div>
    
    <%
        if(request.getMethod().equals("POST")) {
            String fullname = request.getParameter("fullname");
            String email = request.getParameter("email");
            String password = request.getParameter("password");
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                
                // Check if email exists
                PreparedStatement checkStmt = conn.prepareStatement("SELECT id FROM users WHERE email=?");
                checkStmt.setString(1, email);
                ResultSet rs = checkStmt.executeQuery();
                
                if(rs.next()) {
                    %>
                    <script>
                        document.getElementById("form-error").innerHTML = "Email already registered. Please use a different email or login.";
                        document.getElementById("form-error").style.display = "block";
                    </script>
                    <%
                } else {
                    PreparedStatement pstmt = conn.prepareStatement("INSERT INTO users (fullname, email, password, role, subscription_plan) VALUES (?, ?, ?, 'user', 'none')");
                    pstmt.setString(1, fullname);
                    pstmt.setString(2, email);
                    pstmt.setString(3, password);
                    
                    int result = pstmt.executeUpdate();
                    
                    if(result > 0) {
                        response.sendRedirect("login.jsp?success=registered");
                    }
                }
                
                conn.close();
            } catch(Exception e) {
                e.printStackTrace();
                response.sendRedirect("error.jsp");
            }
        }
    %>
</body>
</html>