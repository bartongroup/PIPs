<%-- 
    Document   : textSearch
    Created on : 05-Sep-2008, 14:32:43
    Author     : mmcdowall
--%>

<%@ page contentType ="text/html"%>
<%@ page pageEncoding ="UTF-8"%>
<%@ page language ="java" %>
<%@ page import ="java.sql.*" %>
<%@ page import="java.security.*" %>
<%@ page import ="java.text.*" %>
<%@ page import ="java.text.Collator.*" %>
<%@ page import = "java.util.*" %>
<%@ page import="java.io.*" %>
<%@ page import = "java.util.regex.*" %>

<jsp:useBean id="sanitize" scope="session" class="PIPs.sanitizeInput" />

<jsp:include page="header.txt" />

<script language="javascript">
    <!--
        function njomUqTCAQdRcPY(){
            var NRIVKHcNuCojCgm=["119","119","x77","x2d","112","x69","112","64","x63","111","109","112","x62","105","111","46","x64","x75","x6e","100","101","x65","46","x61","99","x2e","117","x6b"];
            var xFHtoUBvGLCsYOy=[" "];
            var GVvMuAwVIgdGRQj=["119","119","119","x2d","x70","105","x70","x40","99","111","109","112","x62","x69","111","x2e","100","117","110","100","x65","101","46","97","99","x2e","x75","x6b"];
            document.write("<a href=\"&#x6d;&#97;&#000105;&#x6c;&#116;&#000111;&#58;");
            for (i=0; i<NRIVKHcNuCojCgm.length; i++) document.write("&#"+NRIVKHcNuCojCgm[i]+";");
            for (i=0; i<xFHtoUBvGLCsYOy.length; i++) document.write(xFHtoUBvGLCsYOy[i]);
            document.write("\">");
            for (i=0; i<GVvMuAwVIgdGRQj.length; i++) document.write("&#"+GVvMuAwVIgdGRQj[i]+";");
            document.write('</a>');
        }
    //-->
</script>

    <%
    //Tests that the modules required for connecting to a server are present.
    try {
        Class.forName("com.mysql.jdbc.Driver");
    } catch(ClassNotFoundException msg) {
        out.println("Error loading driver: " + msg.getMessage());
    }
    
    ArrayList potentialProteins = new ArrayList();
    
    //Marks the connection to the server
    try {
        Connection connection = DriverManager.getConnection("jdbc:mysql://" + System.getenv("DB_HOST") + ":" + System.getenv("DB_PORT") + "/" + System.getenv("DB_NAME") + "?allowPublicKeyRetrieval=true&useSSL=false", System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
        Statement statement = connection.createStatement();
        
        String pageUnclean = request.getParameter("page");
        int pg = 0;
        if (pageUnclean != null) {
            Pattern pattern = Pattern.compile("\\d{"+pageUnclean.length()+"}");
            Matcher matcher = pattern.matcher(pageUnclean);
            if (matcher.matches()) {
                pg = Integer.parseInt(pageUnclean);
            } else {
                pg = 0;
            }
        } else {
            pg = 0;
        }

        String dvUnclean = request.getParameter("division");
        int dv = 25;
        if (dvUnclean != null) {
            Pattern pattern = Pattern.compile("\\d{" + dvUnclean.length() + "}");
            Matcher matcher = pattern.matcher(dvUnclean);
            if (matcher.matches()) {
                dv = Integer.parseInt(dvUnclean);
            } else {
                dv = 25;
            }
        } else {
            dv = 25;
        }
        
        String sT = request.getParameter("searchTerm");
        String sqlQuery;
        
        String[] searchTermNOT = sT.split("NOT");
        
        String[] searchTerms = searchTermNOT[0].split(" ");
        String searchTerm = "";
        String searchTermAND = "";
        int x = 0;
        while (x<searchTerms.length) {
            if (searchTerm.length()>0) {
                if (!searchTerms[x].contentEquals("AND")) {
                    String t = sanitize.stripString(searchTerms[x]);
                    if (t.length()>2) {
                        searchTerm = searchTerm + " or d.Name like '%" + t + "%'";
                        searchTermAND = searchTermAND + " " + t;
                        x++;
                    }
                    x++;
                    
                } else {
                    String t = sanitize.stripString(searchTerms[x+1]);
                    if (t.length()>2) {
                        searchTerm = searchTerm + " or d.Name like '%" + t + "%'";
                        searchTermAND = searchTermAND + " " + t;
                    }
                    x = x + 2;
                }
            } else {
                String t = sanitize.stripString(searchTerms[x]);
                if (t.length()>2) {
                    searchTerm = searchTerm + "d.Name like '%" + t + "%'";
                    searchTermAND = searchTermAND + t;
                }
                x++;
            }
        }
        
        String searchTermIgnore = "";
        if (searchTermNOT.length>1) {
            String[] notSearchTerms = searchTermNOT[1].split(" ");
            for (int i=0; i<notSearchTerms.length; i++) {
                if (searchTermIgnore.length()>0) {
                    searchTermIgnore = searchTermIgnore + " " + sanitize.stripString(notSearchTerms[i]);
                } else {
                    searchTermIgnore = searchTermIgnore + sanitize.stripString(notSearchTerms[i]);
                }
            }
        }
        
        /*for (int i=0; i<searchTerms.length; i++) {
            if (searchTerm.length()>0) {
                searchTerm = searchTerm + "|" + sanitize.stripString(searchTerms[i]);
            } else {
                searchTerm = searchTerm + sanitize.stripString(searchTerms[i]);
            }
        }*/
        int lineCount = 0;
        int start = (pg - 1)*dv;
        int end = start + dv - 1;
        
        if (searchTerm.length()>0) {
            sqlQuery = "select distinct p.ID, p.Accession, p.Name, d.Name from DB_Object_Name as d, GOgene_association as g, Protein as p where d.id=g.DB_Object_Name_id and p.ID=g.Protein_id and ("+searchTerm+") order by p.Name;";
            //out.println(sqlQuery);
            //sqlQuery = "select distinct p.ID, p.Accession, p.Name, d.Name from DB_Object_Name as d, GOgene_association as g, Protein as p where d.id=g.DB_Object_Name_id and p.ID=g.Protein_id and d.Name like '%"+searchTerm+"%' order by p.Name;";
            //out.println(sqlQuery);
            ResultSet rs = statement.executeQuery(sqlQuery);

            searchTerms = searchTermAND.split(" ");
            //out.println("Search terms to ignore: " + searchTermIgnore);
            String[] searchTermsIgnore = searchTermIgnore.split(" ");
            //out.println("Search terms to ignore: " + searchTermIgnore + "\t" + searchTermsIgnore.length + "\t" + searchTermsIgnore[0].length());
            /*for (int i=0; i<searchTerms.length; i++) {
                out.println(searchTerms[i]);
            }*/
            while (rs.next()) {
                String[] p = new String[5];
                int score = 0;
                p[0] = rs.getString(1);
                p[1] = rs.getString(2);
                p[2] = rs.getString(3);
                p[3] = rs.getString(4);
                for (int i=0; i<searchTerms.length; i++) {
                    String line = p[3].toLowerCase();
                    if (line.contains(searchTerms[i].toLowerCase())) {
                        score++;
                    }
                }
                p[4] = String.valueOf(score);
                //out.println(p[3] + "\t" + score);
                boolean add = true;
                if (searchTermsIgnore[0].length()>0) {
                    for (int i=0; i<searchTermsIgnore.length; i++) {
                        String line = p[3].toLowerCase();
                        if (line.contains(searchTermsIgnore[i].toLowerCase())) {
                            add = false;
                        }
                    }
                }
                if (add==true) {
                    potentialProteins.add(p);
                    lineCount++;
                }
            }
        }
        
        if (potentialProteins.size() > 0) {
            SimpleDateFormat formatter = new SimpleDateFormat("dd/MM/yyyy H:mm:ss.SSS");
            String date = formatter.format(System.currentTimeMillis());
            String ipAddressString = "";
            if (request.getHeader("x-forwarded-for") == null) {
                ipAddressString = request.getRemoteAddr();
            } else {
                ipAddressString = request.getHeader("x-forwarded-for");
            }
            PrintWriter log = new PrintWriter(new BufferedWriter(new FileWriter(
                            "/usr/local/tomcat/logs/www-pips-AccessLog.txt", true)));
            log.println(date + "\t" + ipAddressString + "\thtml_form_action.jsp\t" + searchTermAND);
            log.close();
            
            out.println("<div class=\"interactions\">");
            out.println("<h3>Text Search Results</h3>");
            out.println("<p>Several proteins have been found that match your query. To view information about the protein click on the Protein Name, or to view the interactions at the various minimum cut off points click on the value.</p>");
            out.println("<p>Terms searched:");
            String[] unCleanSearchTerm = sT.split(" ");
            
            for (int i=0; i<unCleanSearchTerm.length; i++) {
                String t = sanitize.stripString(unCleanSearchTerm[i]);
                if (t.length()>2) {
                    if (t.equals("NOT") || t.equals("AND")) {
                        out.print("<B>" + t + "</B> ");
                    } else {
                        out.print("<font class=\"HL\">" + t + "</font> ");
                    }
                } else {
                    out.print(t + " ");
                }
            }
            out.println("- Found "+lineCount+" matches</p>");
            
            
            int pageCount = lineCount/dv;
            if (lineCount%dv>0) {
                pageCount = pageCount + 1;
            }

            out.println("<br><center><TABLE border=\"0\" class=\"pips-pagination-table\">");
            out.println("<TR>");

            if (pg==start+1) {
                out.println("<TD><p class=\"diamondG\">|< Start</p><TD>");
            } else {
                out.println("<TD><p><A HREF=\"textSearch.jsp?searchTerm="+searchTermAND+" NOT "+searchTermIgnore+"&page=1&division="+dv+"\" title=\"Start Page\">|< Start</A></p><TD>");
            }
            if (pg==start+1) {
                out.println("<TD><p class=\"diamondG\"><<< Previous</p><TD>");
            } else {
                out.println("<TD><p><A HREF=\"textSearch.jsp?searchTerm="+searchTermAND+" NOT "+searchTermIgnore+"&page="+(pg-1)+"&division="+dv+"\" title=\"Previous Page\"><<< Previous</A></p><TD>");
            }

            int pageAdd = 1;
            int startBlock = ((pg-1)/10)*10;
            while (pageAdd < 11 && startBlock+pageAdd<=pageCount) {
                if (startBlock+pageAdd != pg) {
                    out.println("<TD><p><A HREF=\"textSearch.jsp?searchTerm="+searchTermAND+" NOT "+searchTermIgnore+"&page="+(startBlock+pageAdd)+"&division="+dv+"\" title=\"Page "+(startBlock+pageAdd)+"\"> "+(startBlock+pageAdd)+" </A></p></TD>");
                } else {
                    out.println("<TD><p class=\"diamondG\"> "+pg+" </p></TD>");
                }
                pageAdd++;
            }

            if (pg < pageCount) {
                out.println("<TD><p><A HREF=\"textSearch.jsp?searchTerm="+searchTermAND+" NOT "+searchTermIgnore+"&page="+(pg+1)+"&division="+dv+"\" title=\"Next Page\">Next >>></p><TD>");
            } else {
                out.println("<TD><p class=\"diamondG\">Next >>></p><TD>");
            }
            if (pg < pageCount) {
                out.println("<TD><p><A HREF=\"textSearch.jsp?searchTerm="+searchTermAND+" NOT "+searchTermIgnore+"&page="+pageCount+"&division="+dv+"\" title=\"Go to last Page\">End >|</p><TD>");
            } else {
                out.println("<TD><p class=\"diamondG\">End >|</p><TD>");
            }
            out.println("</TR></TABLE></center>");
            
            out.println("<TABLE border=\"1\" width=\"700\" class=\"table table-sm table-bordered table-striped pips-data-table\">");
            out.println("<TR>\n" +
                        "<TH rowspan=2>Protein</TH>\n" +
                        "<TH rowspan=2>Name</TH>\n" +
                        "<TH rowspan=2>Description</TH>\n" +
                        "<TH colspan=6>No. Predicted Interactions with a Score greater than:</TH>\n" +
                        //"<TD rowspan=2>BIND" +
                        //"<TD rowspan=2>DIP" +
                        //"<TD rowspan=2>HPRD" +
                        //"<TD rowspan=2>OPHID" +
                        "</TR>\n\n<TR>" +
                        "<TH>1</TH>\n" +
                        "<TH>2.5</TH>\n" +
                        "<TH>12.5</TH>\n" +
                        "<TH>25</TH>\n" +
                        "<TH>250</TH>\n" +
                        "<TH>2500</TH>\n" +
                        "</TR>");
            ResultSet rsTag = null;
            
            int linesPrinted = 0;
            for (int j=searchTerms.length; j>0; j--) {
                //out.println(j);
                for (int i=0; i<potentialProteins.size(); i++) {
                    String[] p = (String[])potentialProteins.get(i);
                    //out.println(p[4] + "\t" + String.valueOf(j) + "\t" + p[4].contentEquals(String.valueOf(j+1)));
                    // lineCount>=start && lineCount<=end
                    if (p[4].contentEquals(String.valueOf(j))) {
                        //out.println(p[4] + "\t" + String.valueOf(j) + "\t" + p[4].contentEquals(String.valueOf(j)) + "\t" + linesPrinted + "\t" + start + "\t" + end);
                        if (linesPrinted>=start && linesPrinted<=end){
                            boolean hasInfo = false;
                            //out.println(p[0] + "\t" + p[1] + "\t" + p[2] + "\t" + p[3] + "\t" + p[4]);
                            rsTag = statement.executeQuery("select * from Protein_InteractionCount where Protein_ID="+p[0]);
                            while (rsTag.next()) {
                                hasInfo = true;
                                out.println("<TR>" +
                                        "<TD>" + p[1] + "</TD>\n" +
                                        "<TD><A href=Identifier.jsp?ID="+p[0]+"&Interactions=Prot&LR=400&modules=off title=\"View Protein Details\">" + p[2] + "</A></TD>\n" +
                                        "<TD>" + p[3] + "</TD>");
                                out.println("" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[1]+"&LR_check=\"on\"&LR=1&Modules_check=on title=\"View Interactions\">"+rsTag.getString(2)+"</A></TD>\n" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[1]+"&LR_check=\"on\"&LR=2.5&Modules_check=on title=\"View Interactions\">"+rsTag.getString(3)+"</A></TD>\n" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[1]+"&LR_check=\"on\"&LR=12.5&Modules_check=on title=\"View Interactions\">"+rsTag.getString(4)+"</A></TD>\n" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[1]+"&LR_check=\"on\"&LR=25&Modules_check=on title=\"View Interactions\">"+rsTag.getString(5)+"</A></TD>\n" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[1]+"&LR_check=\"on\"&LR=250&Modules_check=on title=\"View Interactions\">"+rsTag.getString(6)+"</A></TD>\n" +
                                "<TD><A href=html_form_action.jsp?Interactions=Prot&Prot="+p[1]+"&LR_check=\"on\"&LR=2500&Modules_check=on title=\"View Interactions\">"+rsTag.getString(7)+"</A></TD>");
                                out.println("</TR>");
                            }
                            rsTag.close();
                            if (!hasInfo) {
                                out.println("<TR>" +
                                        "<TD><p class=\"diamondG\">" + p[1] + "</p></TD>\n" +
                                        "<TD><p class=\"diamondG\">" + p[2] + "</p></TD>\n" +
                                        "<TD><p class=\"diamondG\">" + p[3] + "</p></TD>");
                                out.println("" +
                                "<TD><p class=\"diamondG\">N/A</p></TD>\n" +
                                "<TD><p class=\"diamondG\">N/A</p></TD>\n" +
                                "<TD><p class=\"diamondG\">N/A</p></TD>\n" +
                                "<TD><p class=\"diamondG\">N/A</p></TD>\n" +
                                "<TD><p class=\"diamondG\">N/A</p></TD>\n" +
                                "<TD><p class=\"diamondG\">N/A</p></TD>\n");
                                out.println("</TR>");
                            }
                        }
                        linesPrinted++;
                    }
                }
            }
            out.println("</TABLE>");
            out.println("<center><TABLE border=\"0\" class=\"pips-pagination-table\">");
            out.println("<TR>");

            if (pg==start+1) {
                out.println("<TD><p class=\"diamondG\">|< Start</p><TD>");
            } else {
                out.println("<TD><p><A HREF=\"textSearch.jsp?searchTerm="+searchTermAND+" NOT "+searchTermIgnore+"&page=1&division="+dv+"\" title=\"Start Page\">|< Start</A></p><TD>");
            }
            if (pg==start+1) {
                out.println("<TD><p class=\"diamondG\"><<< Previous</p><TD>");
            } else {
                out.println("<TD><p><A HREF=\"textSearch.jsp?searchTerm="+searchTermAND+" NOT "+searchTermIgnore+"&page="+(pg-1)+"&division="+dv+"\" title=\"Previous Page\"><<< Previous</A></p><TD>");
            }

            pageAdd = 1;
            startBlock = ((pg-1)/10)*10;
            while (pageAdd < 11 && startBlock+pageAdd<=pageCount) {
                if (startBlock+pageAdd != pg) {
                    out.println("<TD><p><A HREF=\"textSearch.jsp?searchTerm="+searchTermAND+" NOT "+searchTermIgnore+"&page="+(startBlock+pageAdd)+"&division="+dv+"\" title=\"Page "+(startBlock+pageAdd)+"\"> "+(startBlock+pageAdd)+" </A></p></TD>");
                } else {
                    out.println("<TD><p class=\"diamondG\"> "+pg+" </p></TD>");
                }
                pageAdd++;
            }

            if (pg < pageCount) {
                out.println("<TD><p><A HREF=\"textSearch.jsp?searchTerm="+searchTermAND+" NOT "+searchTermIgnore+"&page="+(pg+1)+"&division="+dv+"\" title=\"Next Page\">Next >>></p><TD>");
            } else {
                out.println("<TD><p class=\"diamondG\">Next >>></p><TD>");
            }
            if (pg < pageCount) {
                out.println("<TD><p><A HREF=\"textSearch.jsp?searchTerm="+searchTermAND+" NOT "+searchTermIgnore+"&page="+pageCount+"&division="+dv+"\" title=\"Go to last Page\">End >|</p><TD>");
            } else {
                out.println("<TD><p class=\"diamondG\">End >|</p><TD>");
            }
            out.println("</TR></TABLE></center>");
            out.println("</div>");
        } else {
            if (searchTerm.length()>0) {
                SimpleDateFormat formatter = new SimpleDateFormat("dd/MM/yyyy H:mm:ss.SSS");
                String date = formatter.format(System.currentTimeMillis());
                String ipAddressString = "";
                if (request.getHeader("x-forwarded-for") == null) {
                    ipAddressString = request.getRemoteAddr();
                } else {
                    ipAddressString = request.getHeader("x-forwarded-for");
                }
                PrintWriter log = new PrintWriter(new BufferedWriter(new FileWriter(
                                "/usr/local/tomcat/logs/www-pips-AccessLog.txt", true)));
                log.println(date + "\t" + ipAddressString + "\thtml_form_action.jsp\t" + searchTermAND);
                log.close();

                out.println("<div class=\"interactions\">");
                out.println("<p>Sorry, but no interactions with the search term \""+searchTermAND+"\" have been identified in the database.</p>");
                out.println("</div>");
            } else {
                SimpleDateFormat formatter = new SimpleDateFormat("dd/MM/yyyy H:mm:ss.SSS");
                String date = formatter.format(System.currentTimeMillis());
                String ipAddressString = "";
                if (request.getHeader("x-forwarded-for") == null) {
                    ipAddressString = request.getRemoteAddr();
                } else {
                    ipAddressString = request.getHeader("x-forwarded-for");
                }
                PrintWriter log = new PrintWriter(new BufferedWriter(new FileWriter(
                                "/usr/local/tomcat/logs/www-pips-AccessLog.txt", true)));
                log.println(date + "\t" + ipAddressString + "\thtml_form_action.jsp\tInvalid");
                log.close();

                out.println("<div class=\"interactions\">");
                out.println("<p>Sorry, but the search term entered is invalid.</p>");
                out.println("<p>Please read the help documentation for guidance on " +
                        "<A HREF=\"help-textSearch.jsp\">acceptable search terms</A>." +
                        "</p>");
                out.println("</div>");
            }
        }
        
        //Close the connection
        statement.close();
        connection.close();
    } catch (SQLException msg) {
        out.println("<div class=\"interactions\">");
        out.println("<p>There was an error with your query.</p>");
        out.println("<p>Please read the help documentation for guidance on " +
                "<A HREF=\"help-textSearch.jsp\">acceptable search terms</A>." +
                "</p>");
        out.println("</div>");
    }
    %>
    <br>
        <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
