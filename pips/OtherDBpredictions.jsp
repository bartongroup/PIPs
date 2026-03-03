<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import = "java.util.*" %>

<jsp:useBean id="sanitize" scope="session" class="PIPs.sanitizeInput" />

<jsp:include page="header.txt" />

        <div class="protInfo">
            <%
            //Check the JDBC modules exist
            try {
                Class.forName("com.mysql.jdbc.Driver");
            } catch(ClassNotFoundException msg) {
                out.println("Error loading driver: " + msg.getMessage());
            }
            
            //Create connection
            try {
                Connection connection = DriverManager.getConnection("jdbc:mysql://" + System.getenv("DB_HOST") + ":" + System.getenv("DB_PORT") + "/" + System.getenv("DB_NAME") + "?allowPublicKeyRetrieval=true&useSSL=false", System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
                Statement statement = connection.createStatement();
                String protID = sanitize.cleanProtID(request.getParameter("Prot"));
                String modules = sanitize.cleanMod(request.getParameter("modules"));
                String Interactions = sanitize.cleanInteractions(request.getParameter("Interactions"));
                String db = request.getParameter("db");
                String sqlSearch = "";
                String evidence = "";
                
                String Uniprot_ID = "";
                String HPRD_ID = "";
                
                //Set up query
                ResultSet dbLinks;
                dbLinks = statement.executeQuery("select Accession from Other_Accession where Protein_ID=" + protID + " and source=\"SwissProt\"");
                if (dbLinks.next()) {
                    Uniprot_ID = dbLinks.getString(1);
                }
                dbLinks = statement.executeQuery("select Accession from Other_Accession where Protein_ID=" + protID + " and source=\"HPRD\"");
                if (dbLinks.next()) {
                    String HPRD_accn = dbLinks.getString(1);
                    String[] hprd_id = HPRD_accn.split("_");
                    HPRD_ID = hprd_id[1];
                }
                
                
                dbLinks = statement.executeQuery("select Name from Protein where ID=" + protID);
                dbLinks.next();
                if (db.compareTo("BIND") == 0) {
                    db = db;
                    sqlSearch = "select distinct p1.ID, p1.Name, p2.ID, p2.Name, format(w.Total_score,0) from Interaction as i, Protein as p1, Protein as p2, WWWInteractionPredictions as w where (i.Protein1_ID=\""+protID+"\" or i.Protein2_ID=\""+protID+"\") and i.source=\""+db+"\" and p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID and p1.ID=w.Protein1_ID and p2.ID=w.Protein2_ID order by w.Total_score desc;";
                    evidence = "<img src=\"images/bind_logo.png\" border=\"0\" title=\"BIND\">";
                    out.println("<h3>" + dbLinks.getString(1) + " Interactions found in " + db + "</h3>");
                } else if (db.compareTo("DIP") == 0) {
                    db = db;
                    sqlSearch = "select distinct p1.ID, p1.Name, p2.ID, p2.Name, format(w.Total_score,0) from Interaction as i, Protein as p1, Protein as p2, WWWInteractionPredictions as w where (i.Protein1_ID=\""+protID+"\" or i.Protein2_ID=\""+protID+"\") and i.source=\""+db+"\" and p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID and p1.ID=w.Protein1_ID and p2.ID=w.Protein2_ID order by w.Total_score desc;";
                    evidence = "<a href=http://dip.doe-mbi.ucla.edu/dip/Search.cgi?SM=3&AC="+Uniprot_ID+"&Search2=Query%20DIP title=\"Link to DIP\"><img src=\"images/dip_logo.png\" border=\"0\"></a>";
                    out.println("<h3>" + dbLinks.getString(1) + " Interactions found in " + db + "</h3>");
                } else if (db.compareTo("HPRD") == 0) {
                    db = db;
                    sqlSearch = "select distinct p1.ID, p1.Name, p2.ID, p2.Name, format(w.Total_score,0) from Interaction as i, Protein as p1, Protein as p2, WWWInteractionPredictions as w where (i.Protein1_ID=\""+protID+"\" or i.Protein2_ID=\""+protID+"\") and i.source=\""+db+"\" and p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID and p1.ID=w.Protein1_ID and p2.ID=w.Protein2_ID order by w.Total_score desc;";
                    evidence = "<a href=http://www.hprd.org/protein/"+HPRD_ID+" title=\"Link to HPRD\"><img src=\"images/HPRDlogo.png\" border=\"0\"></a>";
                    out.println("<h3>" + dbLinks.getString(1) + " Interactions found in " + db + "</h3>");
                } else if (db.compareTo("OPHID") == 0) {
                    db = db;
                    sqlSearch = "select distinct p1.ID, p1.Name, p2.ID, p2.Name, format(w.Total_score,0) from Interaction as i, Protein as p1, Protein as p2, WWWInteractionPredictions as w where (i.Protein1_ID=\""+protID+"\" or i.Protein2_ID=\""+protID+"\") and i.source=\""+db+"\" and p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID and p1.ID=w.Protein1_ID and p2.ID=w.Protein2_ID order by w.Total_score desc;";
                    evidence = "<a href=http://ophid.utoronto.ca/ophid/Ppi?pname="+Uniprot_ID+"&whichproteinid=SwissProt&outputFormat=htmlOutput title=\"Link to OPHID\"><B> O </B></a>";
                    out.println("<h3>" + dbLinks.getString(1) + " Interactions found in " + db + "</h3>");
                } else {
                    db = "ALL";
                    sqlSearch = "select distinct p1.ID, p1.Name, p2.ID, p2.Name, format(w.Total_score,0) from Interaction as i, Protein as p1, Protein as p2, WWWInteractionPredictions as w where (i.Protein1_ID=\""+protID+"\" or i.Protein2_ID=\""+protID+"\") and p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID and p1.ID=w.Protein1_ID and p2.ID=w.Protein2_ID order by w.Total_score desc;";
                    out.println("<h3>" + dbLinks.getString(1) + " Interactions found in BIND, DIP, HPRD and OPHID</h3>");
                }
                
                out.println("<br>");
                out.println("<A href=Identifier.jsp?ID="+protID+"&Interactions="+Interactions+"&LR=400&modules="+modules+" title=\"Back to Protein Details\"><<< Back to "+dbLinks.getString(1)+"</A><br>");
                
                
                
                
                dbLinks = statement.executeQuery(sqlSearch);
                
                out.println("<br><div class=\"table-responsive\"><TABLE border=\"1\" class=\"table table-sm table-bordered table-striped pips-data-table\">");
                out.println("<TR><TH>Protein 1<TH>Protein 2");
                out.println("<TH>PIPs Likelihood Ratio");
                out.println("<TH>Database</TR>");
                
                if (db.compareTo("ALL") != 0) {
                    while (dbLinks.next()) {
                        out.println("<TR><TD><A href=Identifier.jsp?ID="+(String)dbLinks.getString(1)+"&Interactions="+Interactions+"&LR=400&modules="+modules+" title=\"View Protein Details\">"+(String)dbLinks.getString(2)+"</A>");
                        out.println("<TD><A href=Identifier.jsp?ID="+(String)dbLinks.getString(3)+"&Interactions="+Interactions+"&LR=400&modules="+modules+" title=\"View Protein Details\">"+(String)dbLinks.getString(4)+"</A>");
                        String val = (String)dbLinks.getString(5);
                        String concatInt = "";
                        for (int i=0; i<val.length(); i++) {
                            if (val.charAt(i)!=',') {
                                concatInt = concatInt + val.charAt(i);
                            }
                        }
                        val = concatInt;

                        String concatVal = "";
                        if (val.length()>3) {
                            concatVal = concatVal + val.charAt(0);
                            concatVal = concatVal + ".";
                            concatVal = concatVal + val.charAt(1);
                            concatVal = concatVal + val.charAt(2);
                            concatVal = concatVal + "E";
                            Integer lI = new Integer(val.length()-1);
                            concatVal = concatVal + lI.toString();
                            //System.out.println(concatVal);
                        } else {
                            concatVal = val;
                        }
                        out.println("<TD>" + concatVal);
                        out.println("<TD>" + evidence);
                    }
                    
                } else {
                    /*while (dbLinks.next()) {
                        out.println("<TR><TD><A href=Identifier.jsp?ID="+(String)dbLinks.getString(1)+"&Interactions="+Interactions+"&LR=400&modules="+modules+" title=\"View Protein Details\">"+(String)dbLinks.getString(2)+"</A>");
                        out.println("<TD><A href=Identifier.jsp?ID="+(String)dbLinks.getString(3)+"&Interactions="+Interactions+"&LR=400&modules="+modules+" title=\"View Protein Details\">"+(String)dbLinks.getString(4)+"</A>");
                        out.println("<TD>" + evidence);
                    }*/
                    Hashtable intData = new Hashtable(1,1);
                    ArrayList keyRing = new ArrayList();
                    while (dbLinks.next()) {
                        ArrayList pairData = new ArrayList();
                        pairData.add((String)dbLinks.getString(1));
                        pairData.add((String)dbLinks.getString(2));
                        pairData.add((String)dbLinks.getString(3));
                        pairData.add((String)dbLinks.getString(4));
                        String val = (String)dbLinks.getString(5);
                        String concatInt = "";
                        for (int i=0; i<val.length(); i++) {
                            if (val.charAt(i)!=',') {
                                concatInt = concatInt + val.charAt(i);
                            }
                        }
                        val = concatInt;

                        String concatVal = "";
                        if (val.length()>3) {
                            concatVal = concatVal + val.charAt(0);
                            concatVal = concatVal + ".";
                            concatVal = concatVal + val.charAt(1);
                            concatVal = concatVal + val.charAt(2);
                            concatVal = concatVal + "E";
                            Integer lI = new Integer(val.length()-1);
                            concatVal = concatVal + lI.toString();
                            //System.out.println(concatVal);
                        } else {
                            concatVal = val;
                        }
                        pairData.add(concatVal);
                        
                        String label = (String)dbLinks.getString(2) + "-" + (String)dbLinks.getString(4);
                        intData.put(label, pairData);
                        keyRing.add(label);
                    }
                    
                    
                    for (int i=0; i<keyRing.size(); i++) {
                        String e = "";
                        String k = (String)keyRing.get(i);
                        ArrayList pD = (ArrayList)intData.get(k);
                        
                        String p1 = (String)pD.get(0);
                        String p2 = (String)pD.get(2);
                        dbLinks = statement.executeQuery("select distinct(source) from Interaction where (Protein1_ID="+p1+" and Protein2_ID="+p2+") or (Protein1_ID="+p2+" and Protein2_ID="+p1+") order by source;");
                        while (dbLinks.next()) {
                            String line = dbLinks.getString(1);
                            if (line.compareTo("BIND") == 0) {
                                e = e + "b";
                            } else if (line.compareTo("DIP") == 0) {
                                e = e + "d";
                            } else if (line.compareTo("HPRD") == 0) {
                                e = e + "h";
                            } else if (line.compareTo("OPHID") == 0) {
                                e = e + "o";
                            }
                        }
                        
                        // Layout of the search results
                        out.println("<TR><TH><A href=Identifier.jsp?ID="+(String)pD.get(0)+"&Interactions="+Interactions+"&LR=400&modules="+modules+" title=\"View Protein Details\">"+(String)pD.get(1)+"</A>");
                        out.println("<TH><A href=Identifier.jsp?ID="+(String)pD.get(2)+"&Interactions="+Interactions+"&LR=400&modules="+modules+" title=\"View Protein Details\">"+(String)pD.get(3)+"</A>");
                        out.println("<TD>" + (String)pD.get(4));
                        out.println("<TD>");
                        for (int j=0; j<e.length(); j++) {
                            if (e.charAt(j) == 'b') {
                                out.println("<a href=http://bond.unleashedinformatics.com/Action?textquery="+Uniprot_ID+"><img src=\"images/bind_logo.png\" border=\"0\"></a>");
                            } else if (e.charAt(j) == 'd') {
                                out.println("<a href=http://dip.doe-mbi.ucla.edu/dip/Search.cgi?SM=3&AC="+Uniprot_ID+"&Search2=Query%20DIP><img src=\"images/dip_logo.png\" border=\"0\"></a>");
                            } else if (e.charAt(j) == 'h') {
                                out.println("<a href=http://www.hprd.org/protein/"+HPRD_ID+" title=\"Link to HPRD\"><img src=\"images/HPRDlogo.png\" border=\"0\"></a>");
                            } else if (e.charAt(j) == 'o') {
                                out.println("<a href=http://ophid.utoronto.ca/ophid/Ppi?pname="+Uniprot_ID+"&whichproteinid=SwissProt&outputFormat=htmlOutput><B> O </B></a>");
                            }
                        }
                    }
                }
                dbLinks.close();
                out.println("</TABLE></div><BR>");
                out.println("<h4>Key to Databases</h4>");
                out.println("<OL>");
                out.println("<li><img src=\"images/bind_logo.png\" border=\"0\"> - <a href=http://www.bind.ca/ title=\"Link to BIND\">BIND</a>");
                out.println("<li><img src=\"images/dip_logo.png\" border=\"0\"> - <a href=http://dip.doe-mbi.ucla.edu/ title=\"Link to DIP\">DIP</a>");
                out.println("<li><img src=\"images/HPRDlogo.png\" border=\"0\"> - <a href=http://www.hprd.org/ title=\"Link to HPRD\">HPRD</a>");
                out.println("<li><B> O </B> - <a href=http://ophid.utoronto.ca/ophid/ title=\"Link to OPHID\">OPHID\n</OL>\n</p>");
                out.println("</DIV>");
                
                
                //Close the db connection
                statement.close();
                connection.close();
            } catch (SQLException msg) {
                out.println("SQL error 1:<p>"+msg.getMessage()+"</p>");
            }
            %>
            <br>
        </div>
        
        <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
