<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.*" %>

<jsp:include page="header.txt" />
<jsp:useBean id="pip" scope="session" class="PIPs.PIPbean" />
    
<div class="mainPage">
    <%
    /*
    //Create connection
        try {
            Connection connection = DriverManager.getConnection("jdbc:mysql://mysql-ro.compbio.dundee.ac.uk:3306/nucleolar", "mmcdowall", "abc123");
            Statement statement = connection.createStatement();
            
            String sqlQuery = "select ID from Protein";
            //out.println(sqlQuery);
            
            ResultSet rs = statement.executeQuery(sqlQuery);
            while (rs.next()) {
                out.println(">"+rs.getString("ID")+"|");
                //out.println(rs.getString("AA_sequence"));
                out.println("<br><br>");
            }
            rs.close();
            
            //Close the db connection
            statement.close();
            connection.close();
            
        } catch (SQLException msg) {
            out.println("SQL error 1:<p>"+msg.getMessage()+"</p>");
        }
    */
    
    DateFormat df = DateFormat.getDateInstance();
    out.println(System.currentTimeMillis());
    %>
</div>



</html>
