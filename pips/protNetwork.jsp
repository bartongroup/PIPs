<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.Collator.*" %>

<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">

<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Predicted human protein-protein interaction browser</title>
        <LINK REL=stylesheet HREF="style.css" TYPE="text/css">
        
        <script language="JavaScript">
            <!-- 
            function pass() { 
                document.gView.setProt(document.param.prot.value);
                document.gView.setLR(document.param.lrCutOff.value);
                document.gView.setDepth(document.param.depth.value);
                document.gView.setChildren(document.param.children.value);
            } //-->  
        </script>
    
    </head>
    <body>
    <div class="headerImage">
        <a href="http://www.dundee.ac.uk"><img src="images/logo_clear_small.png" border="0"></a>
    </div>

    <div class="headerTitle">
        <h1>Predicted human protein-protein interaction browser</h1>
    </div>
    
    <div class="menuCol">
        <TABLE width="100%">
            <TR>
                <TD><A href="index.jsp">Home</A></TD>
            </TR>
            <TR>
                <TD><A href="search.jsp">Search</A></TD>
            </TR>
            <TR>
                <TD><A href="HelpDoc.jsp">Help</A></TD>
            </TR>
            <TR>
                <TD><A href="http://www.compbio.dundee.ac.uk">The Barton Group</A></TD>
            </TR>
        </TABLE>
    </div>

    <div class="mainPage">
    <table>
    <form name=param action="startGView.jsp" method="get">
        <input type=hidden name=protID value="5006">
        <tr><td>
        Likelihood Ratio Cut Off: </td><td><input type=text name="lrCutOff" value="1000"></td></tr>
        <tr><td>
        Depth: </td><td><select name="depth" size="1">
            <option selected>1
            <option>2
            <option>3
        </select>
        </td></tr>
        <tr><td>
        Include Children:</td><td>
        Yes: <input type="radio" name="children" value="true" checked>
        No: <input type="radio" name="children" value="false">
        </td></tr><tr><td>
        <input type=submit value="Create Network ...">
    </form>
    </td></tr>
    </table>
    </div>
        
        <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
