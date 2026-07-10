<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    Integer userId = (Integer)session.getAttribute("userId");
    String userName = (String)session.getAttribute("userName");
    String subscriptionPlan = (String)session.getAttribute("subscriptionPlan");
    
    // Handle cancellation
    String cancel = request.getParameter("cancel");
    if("true".equals(cancel)) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
            
            PreparedStatement pstmt = conn.prepareStatement("UPDATE users SET subscription_plan='none', subscription_expiry=NULL WHERE id=?");
            pstmt.setInt(1, userId);
            pstmt.executeUpdate();
            
            pstmt = conn.prepareStatement("UPDATE subscriptions SET status='cancelled' WHERE user_id=? AND status='active'");
            pstmt.setInt(1, userId);
            pstmt.executeUpdate();
            
            session.setAttribute("subscriptionPlan", "none");
            
            conn.close();
            response.sendRedirect("userSubscription.jsp?cancelled=true");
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
    <title>My Subscription - Online EBook Manager</title>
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
                <a href="userProfile.jsp">Profile</a>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <% if("true".equals(request.getParameter("cancelled"))) { %>
            <div style="background: #fed7d7; color: #e53e3e; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
                Your subscription has been cancelled.
            </div>
        <% } %>

        <div style="background: white; padding: 40px; border-radius: 10px;">
            <h2 style="color: #333; margin-bottom: 30px;">Subscription Details</h2>
            
            <%
                if("none".equals(subscriptionPlan)) {
            %>
                <div style="text-align: center; padding: 40px;">
                    <div style="font-size: 64px; margin-bottom: 20px;">📭</div>
                    <h3 style="color: #666; margin-bottom: 20px;">No Active Subscription</h3>
                    <p style="color: #666; margin-bottom: 30px;">Subscribe to access premium features and unlimited books.</p>
                    <a href="userSubscribe.jsp" class="btn btn-primary">View Plans</a>
                </div>
            <%
                } else {
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                        
                        PreparedStatement pstmt = conn.prepareStatement("SELECT * FROM subscriptions WHERE user_id=? AND status='active' ORDER BY created_at DESC LIMIT 1");
                        pstmt.setInt(1, userId);
                        ResultSet rs = pstmt.executeQuery();
                        
                        if(rs.next()) {
                            String plan = rs.getString("plan");
                            double amount = rs.getDouble("amount");
                            String startDate = rs.getString("start_date");
                            String endDate = rs.getString("end_date");
                            String created = rs.getString("created_at");
            %>
            
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 30px;">
                <div>
                    <h3 style="color: #667eea; margin-bottom: 20px;">Current Plan</h3>
                    <div style="background: #f7fafc; padding: 30px; border-radius: 10px;">
                        <div style="font-size: 48px; color: #667eea; margin-bottom: 10px;">
                            <%= plan.toUpperCase() %>
                        </div>
                        <p style="color: #666; margin-bottom: 20px;">
                            <% if("basic".equals(plan)) { %>
                                Access to 100+ books with basic features
                            <% } else if("premium".equals(plan)) { %>
                                Unlimited access with premium features
                            <% } else if("annual".equals(plan)) { %>
                                All premium features with annual savings
                            <% } %>
                        </p>
                        <div style="border-top: 1px solid #e2e8f0; padding-top: 20px;">
                            <p style="color: #333; margin-bottom: 10px;"><strong>Amount Paid:</strong> $<%= String.format("%.2f", amount) %></p>
                            <p style="color: #333; margin-bottom: 10px;"><strong>Start Date:</strong> <%= startDate %></p>
                            <p style="color: #333; margin-bottom: 10px;"><strong>End Date:</strong> <%= endDate %></p>
                            <p style="color: #333; margin-bottom: 10px;"><strong>Status:</strong> 
                                <span style="color: #48bb78;">● Active</span>
                            </p>
                        </div>
                    </div>
                </div>
                
                <div>
                    <h3 style="color: #667eea; margin-bottom: 20px;">Plan Benefits</h3>
                    <div style="background: #f7fafc; padding: 30px; border-radius: 10px;">
                        <ul style="list-style: none;">
                            <li style="padding: 10px 0; color: #333;">✓ Unlimited reading</li>
                            <li style="padding: 10px 0; color: #333;">✓ Access on all devices</li>
                            <li style="padding: 10px 0; color: #333;">✓ Offline reading</li>
                            <% if("premium".equals(plan) || "annual".equals(plan)) { %>
                                <li style="padding: 10px 0; color: #333;">✓ Premium content access</li>
                                <li style="padding: 10px 0; color: #333;">✓ Priority support</li>
                                <li style="padding: 10px 0; color: #333;">✓ Early access to new books</li>
                            <% } %>
                            <% if("annual".equals(plan)) { %>
                                <li style="padding: 10px 0; color: #333;">✓ Free merchandise</li>
                                <li style="padding: 10px 0; color: #333;">✓ 1-on-1 reading coach</li>
                            <% } %>
                        </ul>
                    </div>
                    
                    <div style="margin-top: 20px; display: flex; gap: 10px;">
                        <a href="userSubscribe.jsp" class="btn btn-primary" style="flex: 1;">Change Plan</a>
                        <a href="userSubscription.jsp?cancel=true" class="btn btn-danger" style="flex: 1;" onclick="return confirm('Are you sure you want to cancel your subscription? You will lose access to premium features.')">Cancel Subscription</a>
                    </div>
                </div>
            </div>
            
            <%
                        } else {
            %>
                <div style="text-align: center; padding: 40px;">
                    <p style="color: #666;">No subscription history found.</p>
                </div>
            <%
                        }
                        conn.close();
                    } catch(Exception e) {
                        e.printStackTrace();
                    }
                }
            %>
        </div>

        <!-- Subscription History -->
        <div style="margin-top: 30px;">
            <h3 style="color: white; margin-bottom: 20px;">Subscription History</h3>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>Plan</th>
                            <th>Amount</th>
                            <th>Start Date</th>
                            <th>End Date</th>
                            <th>Status</th>
                            <th>Purchase Date</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                                PreparedStatement pstmt = conn.prepareStatement("SELECT * FROM subscriptions WHERE user_id=? ORDER BY created_at DESC");
                                pstmt.setInt(1, userId);
                                ResultSet rs = pstmt.executeQuery();
                                
                                while(rs.next()) {
                                    String plan = rs.getString("plan");
                                    double amount = rs.getDouble("amount");
                                    String startDate = rs.getString("start_date");
                                    String endDate = rs.getString("end_date");
                                    String status = rs.getString("status");
                                    String created = rs.getString("created_at");
                        %>
                        <tr>
                            <td><%= plan.toUpperCase() %></td>
                            <td>$<%= String.format("%.2f", amount) %></td>
                            <td><%= startDate %></td>
                            <td><%= endDate %></td>
                            <td>
                                <span style="color: <%= "active".equals(status) ? "#48bb78" : ("expired".equals(status) ? "#e53e3e" : "#ed8936") %>;">
                                    <%= status.toUpperCase() %>
                                </span>
                            </td>
                            <td><%= created %></td>
                        </tr>
                        <%
                                }
                                conn.close();
                            } catch(Exception e) {
                                e.printStackTrace();
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>

        <footer class="footer">
            <p>&copy; Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>