<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    Integer userId = (Integer)session.getAttribute("userId");
    String bookId = request.getParameter("bookId");
    String pageStr = request.getParameter("page");
    
    if(userId != null && bookId != null && pageStr != null) {
        try {
            int currentPage = Integer.parseInt(pageStr);
            
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/ebook_manager", "root", "");
            
            // Check if reading history exists
            PreparedStatement checkStmt = conn.prepareStatement("SELECT id FROM reading_history WHERE user_id=? AND book_id=?");
            checkStmt.setInt(1, userId);
            checkStmt.setString(2, bookId);
            ResultSet rs = checkStmt.executeQuery();
            
            if(rs.next()) {
                // Update existing record
                PreparedStatement updateStmt = conn.prepareStatement("UPDATE reading_history SET last_page=? WHERE user_id=? AND book_id=?");
                updateStmt.setInt(1, currentPage);
                updateStmt.setInt(2, userId);
                updateStmt.setString(3, bookId);
                updateStmt.executeUpdate();
            } else {
                // Insert new record
                PreparedStatement insertStmt = conn.prepareStatement("INSERT INTO reading_history (user_id, book_id, last_page) VALUES (?, ?, ?)");
                insertStmt.setInt(1, userId);
                insertStmt.setString(2, bookId);
                insertStmt.setInt(3, currentPage);
                insertStmt.executeUpdate();
            }
            
            conn.close();
        } catch(Exception e) {
            e.printStackTrace();
        }
    }
%>