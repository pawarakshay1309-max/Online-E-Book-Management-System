<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    Integer userId = (Integer)session.getAttribute("userId");
    String currentPlan = (String)session.getAttribute("subscriptionPlan");
    
    // Handle subscription purchase
    if(request.getMethod().equals("POST")) {
        String plan = request.getParameter("plan");
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
            
            // Update user subscription
            PreparedStatement pstmt = conn.prepareStatement("UPDATE users SET subscription_plan=?, subscription_expiry=DATE_ADD(CURDATE(), INTERVAL 30 DAY) WHERE id=?");
            pstmt.setString(1, plan);
            pstmt.setInt(2, userId);
            pstmt.executeUpdate();
            
            // Add to subscriptions table
            pstmt = conn.prepareStatement("INSERT INTO subscriptions (user_id, plan, amount, start_date, end_date) VALUES (?, ?, ?, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 30 DAY))");
            pstmt.setInt(1, userId);
            pstmt.setString(2, plan);
            
            double amount = 0;
            if("basic".equals(plan)) amount = 9.99;
            else if("premium".equals(plan)) amount = 19.99;
            else if("annual".equals(plan)) amount = 99.99;
            
            pstmt.setDouble(3, amount);
            pstmt.executeUpdate();
            
            session.setAttribute("subscriptionPlan", plan);
            
            conn.close();
            response.sendRedirect("userSubscribe.jsp?success=true");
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
    <title>Subscription Plans - Online EBook Manager</title>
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
                <a href="userSubscribe.jsp" class="active">Subscription</a>
                <a href="userProfile.jsp">Profile</a>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <% if("true".equals(request.getParameter("success"))) { %>
            <div style="background: #c6f6d5; color: #38a169; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
                Subscription successful! Enjoy unlimited reading.
            </div>
        <% } %>

        <div style="text-align: center; margin-bottom: 40px;">
            <h2 style="color: white; margin-bottom: 10px;">Choose Your Plan</h2>
            <p style="color: rgba(255,255,255,0.9);">Get unlimited access to thousands of eBooks</p>
        </div>

        <div class="plans-container">
            <!-- Basic Plan -->
            <div class="plan-card">
                <h3 class="plan-name">Basic</h3>
                <div class="plan-price">&#8377;499<small>/month</small></div>
                <ul class="plan-features">
                    <li>✓ Access to 100+ books</li>
                    <li>✓ Read on any device</li>
                    <li>✓ Basic support</li>
                    <li>✗ Offline reading</li>
                    <li>✗ Premium content</li>
                </ul>
                <% if(!"basic".equals(currentPlan) && !"premium".equals(currentPlan) && !"annual".equals(currentPlan)) { %>
                    <form method="POST">
                        <input type="hidden" name="plan" value="basic">
                        <button type="submit" class="btn btn-primary" style="width: 100%;">Subscribe</button>
                    </form>
                <% } else if("basic".equals(currentPlan)) { %>
                    <button class="btn btn-secondary" style="width: 100%;" disabled>Current Plan</button>
                <% } else { %>
                    <button class="btn btn-secondary" style="width: 100%;" disabled>Upgrade to Premium</button>
                <% } %>
            </div>

            <!-- Premium Plan -->
            <div class="plan-card featured">
                <h3 class="plan-name">Premium</h3>
                <div class="plan-price">&#8377;999<small>/month</small></div>
                <ul class="plan-features">
                    <li>✓ Unlimited book access</li>
                    <li>✓ Read on any device</li>
                    <li>✓ Priority support</li>
                    <li>✓ Offline reading</li>
                    <li>✓ Premium content</li>
                    <li>✓ Early access to new books</li>
                </ul>
                <% if(!"premium".equals(currentPlan) && !"annual".equals(currentPlan)) { %>
                    <form method="POST">
                        <input type="hidden" name="plan" value="premium">
                        <button type="submit" class="btn btn-primary" style="width: 100%;">Subscribe</button>
                    </form>
                <% } else if("premium".equals(currentPlan)) { %>
                    <button class="btn btn-secondary" style="width: 100%;" disabled>Current Plan</button>
                <% } else { %>
                    <button class="btn btn-secondary" style="width: 100%;" disabled>Downgrade to Premium</button>
                <% } %>
            </div>

            <!-- Annual Plan -->
            <div class="plan-card">
                <h3 class="plan-name">Annual</h3>
                <div class="plan-price">&#8377;2599<small>/year</small></div>
                <ul class="plan-features">
                    <li>✓ All Premium features</li>
                    <li>✓ Save 58% annually</li>
                    <li>✓ Exclusive content</li>
                    <li>✓ Free merchandise</li>
                    <li>✓ 1-on-1 reading coach</li>
                    <li>✓ Cancel anytime</li>
                </ul>
                <% if(!"annual".equals(currentPlan)) { %>
                    <form method="POST">
                        <input type="hidden" name="plan" value="annual">
                        <button type="submit" class="btn btn-primary" style="width: 100%;">Subscribe</button>
                    </form>
                <% } else { %>
                    <button class="btn btn-secondary" style="width: 100%;" disabled>Current Plan</button>
                <% } %>
            </div>
        </div>

        <footer class="footer">
            <p>&copy; Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>