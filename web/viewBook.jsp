<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String bookId = request.getParameter("id");
    if(bookId == null) {
        response.sendRedirect("userBooks.jsp");
        return;
    }
    
    String userName = (String)session.getAttribute("userName");
    String userRole = (String)session.getAttribute("userRole");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Details - Online EBook Manager</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <h1>📚 Online EBook Manager</h1>
            </div>
            <nav class="nav">
                <% if("admin".equals(userRole)) { %>
                    <a href="adminDashboard.jsp">Dashboard</a>
                    <a href="adminManageBooks.jsp">Manage Books</a>
                <% } else { %>
                    <a href="userDashboard.jsp">Dashboard</a>
                    <a href="userBooks.jsp">Browse Books</a>
                    <a href="userSubscribe.jsp">Subscription</a>
                    <a href="userProfile.jsp">Profile</a>
                <% } %>
                <a href="logout.jsp" style="color: #e53e3e;">Logout</a>
            </nav>
        </header>

        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
                
                PreparedStatement pstmt = conn.prepareStatement("SELECT * FROM books WHERE id=?");
                pstmt.setString(1, bookId);
                ResultSet rs = pstmt.executeQuery();
                
                if(rs.next()) {
                    String title = rs.getString("title");
                    String author = rs.getString("author");
                    String category = rs.getString("category");
                    String description = rs.getString("description");
                    int pages = rs.getInt("pages");
                    int views = rs.getInt("views");
                    int downloads = rs.getInt("downloads");
                    String uploadDate = rs.getString("upload_date");
        %>
        
        <div style="background: white; padding: 40px; border-radius: 10px;">
            <div style="display: grid; grid-template-columns: 300px 1fr; gap: 40px;">
                <div>
                    <div class="book-cover" style="height: 400px;">
                        <%= title %>
                    </div>
                </div>
                
                <div>
                    <h1 style="color: #333; margin-bottom: 10px; font-size: 32px;"><%= title %></h1>
                    <p style="color: #666; font-size: 18px; margin-bottom: 20px;">by <strong><%= author %></strong></p>
                    
                    <span class="book-category" style="font-size: 14px; margin-bottom: 20px;"><%= category %></span>
                    
                    <div style="margin: 20px 0; padding: 20px 0; border-top: 1px solid #e2e8f0; border-bottom: 1px solid #e2e8f0;">
                        <p style="color: #333; line-height: 1.8;"><%= description != null ? description : "No description available." %></p>
                    </div>
                    
                    <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; margin-bottom: 30px;">
                        <div>
                            <p style="color: #666; font-size: 14px;">Pages</p>
                            <p style="color: #333; font-size: 18px; font-weight: 600;"><%= pages > 0 ? pages : "N/A" %></p>
                        </div>
                        <div>
                            <p style="color: #666; font-size: 14px;">Views</p>
                            <p style="color: #333; font-size: 18px; font-weight: 600;"><%= views %></p>
                        </div>
                        <div>
                            <p style="color: #666; font-size: 14px;">Upload Date</p>
                            <p style="color: #333; font-size: 18px; font-weight: 600;"><%= uploadDate %></p>
                        </div>
                    </div>
                    
                    <div style="display: flex; gap: 20px;">
                        <a href="readBook.jsp?id=<%= bookId %>" class="btn btn-primary" style="padding: 15px 40px;">Read Now</a>
                        <% if("admin".equals(userRole)) { %>
                            <a href="adminManageBooks.jsp" class="btn btn-secondary" style="padding: 15px 40px;">Back to Manage</a>
                        <% } else { %>
                            <a href="userBooks.jsp" class="btn btn-secondary" style="padding: 15px 40px;">Back to Books</a>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
        
        <%
                } else {
        %>
            <div style="background: white; padding: 40px; border-radius: 10px; text-align: center;">
                <h2 style="color: #e53e3e;">Book not found</h2>
                <p style="margin: 20px 0;">The book you're looking for doesn't exist or has been removed.</p>
                <a href="userBooks.jsp" class="btn btn-primary">Browse Books</a>
            </div>
        <%
                }
                conn.close();
            } catch(Exception e) {
                e.printStackTrace();
            }
        %>

        <footer class="footer">
            <p>&copy; Online EBook Manager. All rights reserved.</p>
        </footer>
    </div>
</body>
</html>