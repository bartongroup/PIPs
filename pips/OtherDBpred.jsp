<%@ page contentType ="text/html"%>
<%@ page pageEncoding ="UTF-8"%>
<%@ page language ="java" %>
<%@ page import ="java.sql.*" %>
<%@ page import="java.security.*" %>
<%@ page import ="java.text.*" %>
<%@ page import ="java.text.Collator.*" %>
<%@ page import = "java.util.*" %>
<%@ page import="java.io.*" %>

<jsp:useBean id="sanitize" scope="session" class="PIPs.sanitizeInput" />

<jsp:include page="headerSort.txt" />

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
                int sigFig = 3;
                
                String Uniprot_ID = "";
                String HPRD_ID = "";
                
                //Set up query
                ResultSet dbLinks, dbScores;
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
                    //if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name)
                    //sqlSearch = "select distinct if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name) from Interaction as i, Protein as p1, Protein as p2 where (i.Protein1_ID=\""+protID+"\" or i.Protein2_ID=\""+protID+"\") and i.source=\""+db+"\" and p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID;";
                    sqlSearch = "select distinct if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name) from (select Protein1_ID, Protein2_ID from Interaction where Protein1_ID=\""+protID+"\" and source=\""+db+"\" UNION ALL select Protein1_ID, Protein2_ID from Interaction where Protein2_ID=\""+protID+"\" and source=\""+db+"\") as i, Protein as p1, Protein as p2 where p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID;";
                    evidence = "<img src=\"images/bind_logo.png\" border=\"0\" title=\"BIND\">";
                    //out.println("<h3>" + dbLinks.getString(1) + " Interactions found in " + db + "</h3>");
                } else if (db.compareTo("DIP") == 0) {
                    db = db;
                    //sqlSearch = "select distinct if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name) from Interaction as i, Protein as p1, Protein as p2 where (i.Protein1_ID=\""+protID+"\" or i.Protein2_ID=\""+protID+"\") and i.source=\""+db+"\" and p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID;";
                    sqlSearch = "select distinct if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name) from (select Protein1_ID, Protein2_ID from Interaction where Protein1_ID=\""+protID+"\" and source=\""+db+"\" UNION ALL select Protein1_ID, Protein2_ID from Interaction where Protein2_ID=\""+protID+"\" and source=\""+db+"\") as i, Protein as p1, Protein as p2 where p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID;";
                    evidence = "<a href=http://dip.doe-mbi.ucla.edu/dip/Search.cgi?SM=3&AC="+Uniprot_ID+"&Search2=Query%20DIP title=\"Link to DIP\"><img src=\"images/dip_logo.png\" border=\"0\"></a>";
                    //out.println("<h3>" + dbLinks.getString(1) + " Interactions found in " + db + "</h3>");
                } else if (db.compareTo("HPRD") == 0) {
                    db = db;
                    //sqlSearch = "select distinct if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name) from Interaction as i, Protein as p1, Protein as p2 where (i.Protein1_ID=\""+protID+"\" or i.Protein2_ID=\""+protID+"\") and i.source=\""+db+"\" and p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID;";
                    sqlSearch = "select distinct if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name) from (select Protein1_ID, Protein2_ID from Interaction where Protein1_ID=\""+protID+"\" and source=\""+db+"\" UNION ALL select Protein1_ID, Protein2_ID from Interaction where Protein2_ID=\""+protID+"\" and source=\""+db+"\") as i, Protein as p1, Protein as p2 where p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID;";
                    evidence = "<a href=http://www.hprd.org/protein/"+HPRD_ID+" title=\"Link to HPRD\"><img src=\"images/HPRDlogo.png\" border=\"0\"></a>";
                    //out.println("<h3>" + dbLinks.getString(1) + " Interactions found in " + db + "</h3>");
                } else if (db.compareTo("OPHID") == 0) {
                    db = db;
                    //sqlSearch = "select distinct if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name) from Interaction as i, Protein as p1, Protein as p2 where (i.Protein1_ID=\""+protID+"\" or i.Protein2_ID=\""+protID+"\") and i.source=\""+db+"\" and p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID;";
                    sqlSearch = "select distinct if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name) from (select Protein1_ID, Protein2_ID from Interaction where Protein1_ID=\""+protID+"\" and source=\""+db+"\" UNION ALL select Protein1_ID, Protein2_ID from Interaction where Protein2_ID=\""+protID+"\" and source=\""+db+"\") as i, Protein as p1, Protein as p2 where p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID;";
                    //evidence = "<a href=http://ophid.utoronto.ca/ophid/Ppi?pname="+Uniprot_ID+"&whichproteinid=SwissProt&outputFormat=htmlOutput title=\"Link to OPHID\"><B> O </B></a>";
                    evidence = "<a href=http://128.100.65.19/ophid/Ppi?pname="+Uniprot_ID+"&whichproteinid=SwissProt&outputFormat=htmlOutput title=\"Link to OPHID\"><B> O </B></a>";
                    //out.println("<h3>" + dbLinks.getString(1) + " Interactions found in " + db + "</h3>");
                } else {
                    db = "ALL";
                    //sqlSearch = "select distinct if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name) from Interaction as i, Protein as p1, Protein as p2 where (i.Protein1_ID=\""+protID+"\" or i.Protein2_ID=\""+protID+"\") and p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID;";
                    sqlSearch = "select distinct if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name) from (select Protein1_ID, Protein2_ID from Interaction where Protein1_ID=\""+protID+"\" UNION ALL select Protein1_ID, Protein2_ID from Interaction where Protein2_ID=\""+protID+"\") as i, Protein as p1, Protein as p2 where p1.ID=i.Protein1_ID and p2.ID=i.Protein2_ID;";
                    db = "BIND, DIP, HPRD and OPHID";
                    //out.println("<h3>" + dbLinks.getString(1) + " Interactions found in BIND, DIP, HPRD and OPHID</h3>");
                }
                
                out.println("<A href=Identifier.jsp?ID="+protID+"&Interactions="+Interactions+"&LR=400&modules="+modules+" title=\"Back to Protein Details\"><<< Back to "+dbLinks.getString(1)+"</A><br>");
                out.println("<h3>" + dbLinks.getString(1) + " Interactions found in " + db + "</h3>");
                
                
                
                dbLinks = statement.executeQuery(sqlSearch);
                
                out.println("<br><div class=\"table-responsive\"><TABLE border=\"1\" id=\"sortable_table\" class=\"table table-sm table-bordered table-striped pips-data-table\">");
                out.println("<thead><TR><TH mochi:format=\"str\">Protein 1</TH><TH mochi:format=\"str\">Protein 2</TH>");
                out.println("<TH mochi:format=\"numeric\">PIPs Score</TH>");
                out.println("<TH mochi:format=\"istr\">Database</TH></TR></thead><tbody>");
                
                Hashtable intData = new Hashtable(1,1);
                ArrayList keyRing = new ArrayList();
                while (dbLinks.next()) {
                    ArrayList pairData = new ArrayList();
                    pairData.add((String)dbLinks.getString(1));
                    pairData.add((String)dbLinks.getString(2));
                    pairData.add((String)dbLinks.getString(3));
                    pairData.add((String)dbLinks.getString(4));

                    String label = (String)dbLinks.getString(2) + "-" + (String)dbLinks.getString(4);
                    intData.put(label, pairData);
                    keyRing.add(label);
                }

                Hashtable intData2 = new Hashtable(1,1);
                ArrayList keyRing2 = new ArrayList();
                int[] l = new int[keyRing.size()];
                for (int i=0; i<keyRing.size(); i++) {
                    String e = "";
                    String k = (String)keyRing.get(i);
                    ArrayList pD = (ArrayList)intData.get(k);

                    String p1 = (String)pD.get(0);
                    String p1Score = (String)pD.get(1);
                    String p2 = (String)pD.get(2);
                    String p2Score = (String)pD.get(3);

                    ArrayList pairData = new ArrayList();
                    pairData.add(p1);
                    pairData.add(p1Score);
                    pairData.add(p2);
                    pairData.add(p2Score);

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

                    String val;
                    dbLinks = statement.executeQuery("select format(Total_score,0) from WWWInteractionPredictions where (Protein1_ID="+p1+" and Protein2_ID="+p2+") or (Protein1_ID="+p2+" and Protein2_ID="+p1+");");
                    String concatVal = "";
                    if (dbLinks.next()) {
                        val = (String)dbLinks.getString(1);
                        String concatInt = "";
                        for (int j=0; j<val.length(); j++) {
                            if (val.charAt(j)!=',') {
                                concatInt = concatInt + val.charAt(j);
                            }
                        }
                        val = concatInt;
                        double lr = Double.parseDouble(val);
                        double ln;
                        lr = lr/400;
                        val = Double.toString(lr);
                        if (lr>=1000) {
                            int dotLocation = val.indexOf(".");
                            //out.println(val.length() + " " + dotLocation + " " + val.length() + " " + val);
                            val = "" + val.charAt(0) + "" + val.charAt(1) + "" + val.charAt(2);
                            if (dotLocation < 0) {
                                dotLocation = val.length();
                            }
                            for (int j=3; j<dotLocation; j++) {
                                val = val + "0";
                            }
                            ln = Double.parseDouble(val);
                        } else if (lr>=100) {
                            ln = lr%1;
                            ln = lr - ln;
                        } else {
                            ln = lr;
                        }
                        val = String.valueOf(ln);
                        int sigCount = 0;
                        boolean startSig = false;
                        concatVal = "";
                        if (ln>=1000) {
                            //out.println(">1000");
                            concatVal = concatVal + val.charAt(0);
                            concatVal = concatVal + ".";
                            concatVal = concatVal + val.charAt(1);
                            concatVal = concatVal + val.charAt(2);
                            concatVal = concatVal + val.charAt(3);
                            DecimalFormat fmtObj = new DecimalFormat("####0.00");
                            double cV = Double.parseDouble(concatVal);
                            concatVal = fmtObj.format(cV);
                            concatVal = concatVal + "E";
                            int lI = val.indexOf(".");
                            concatVal = concatVal + (lI-1);
                            //System.out.println(concatVal);
                        } else if (ln>=100) {
                            //out.println("First Escape");
                            concatVal = concatVal + val.charAt(0);
                            concatVal = concatVal + val.charAt(1);
                            concatVal = concatVal + val.charAt(2);
                            concatVal = concatVal + ".";
                            concatVal = concatVal + val.charAt(3);
                            concatVal = val;
                        } else if (ln>=1) {
                            //out.println("1");
                            for (int j=0; j<val.length(); j++) {
                                if (val.charAt(j)=='0' && j==0) {
                                    concatVal = concatVal + "0";
                                } else if (val.charAt(j)=='0' && startSig==false) {
                                    concatVal = concatVal + "0";
                                } else if (val.charAt(j)=='.') {
                                    concatVal = concatVal + ".";
                                } else if (sigCount==sigFig) {
                                    DecimalFormat fmtObj = new DecimalFormat("####0.00");
                                    double cV = Double.parseDouble(concatVal);
                                    concatVal = fmtObj.format(cV);
                                    break;
                                } else {
                                    startSig = true;
                                    sigCount++;
                                    concatVal = concatVal + val.charAt(j);
                                }
                            }
                        } else if (ln<1) {
                            for (int j=0; j<val.length(); j++) {
                                if (val.charAt(j)=='0' && j==0) {
                                    concatVal = concatVal + "0";
                                } else if (val.charAt(j)=='0' && startSig==false) {
                                    concatVal = concatVal + "0";
                                } else if (val.charAt(j)=='.') {
                                    concatVal = concatVal + ".";
                                } else if (sigCount==sigFig) {
                                    if (concatVal.length()>7) {
                                        String newVal = concatVal.substring(concatVal.length()-3,concatVal.length());
                                        concatVal = newVal.charAt(0) + "." + newVal.substring(1, newVal.length()) + val.charAt(j);
                                        DecimalFormat fmtObj = new DecimalFormat("####0.00");
                                        double cV = Double.parseDouble(concatVal);
                                        concatVal = fmtObj.format(cV) + "E-" + (concatVal.length()-4);
                                    } else {
                                        concatVal = concatVal + val.charAt(j);
                                        DecimalFormat fmtObj = new DecimalFormat("####0.000");
                                        double cV = Double.parseDouble(concatVal);
                                        concatVal = fmtObj.format(cV);
                                    }
                                    break;
                                } else {
                                    startSig = true;
                                    sigCount++;
                                    concatVal = concatVal + val.charAt(j);
                                }
                            }
                        } else {
                            //out.println("Second Escape");
                            concatVal = val;
                        }
                    } else {
                        concatVal = "N/A";
                    }
                    
                    
                    
                    /*l[i] = Integer.valueOf(val).intValue();
                    String label = val + ":" + k;
                    intData.put(label, pairData);
                    keyRing2.add(val + ":" + k);
                }

                //Collections.sort(keyRing2);
                Arrays.sort(l);


                String[] kRSorted = new String[keyRing2.size()];
                for (int i=0; i<keyRing2.size(); i++) {
                    String k = (String)keyRing2.get(i);
                    String[] k1 = k.split(":");
                    int v = Integer.valueOf(k1[0]).intValue();
                    boolean filled = false;
                    for (int j=0; j<l.length && filled == false; j++) {
                        if (v==l[j]) {
                            kRSorted[j] = k1[0] + ":" + k1[1];
                            filled = true;
                        }
                    }
                }


                for (int i=kRSorted.length-1; i>=0; i--) {
                    String e = "";
                    String k = kRSorted[i];
                    String[] k1 = k.split(":");
                    ArrayList pD = (ArrayList)intData2.get(k);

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

                    String val = k1[0];
                    
                    //String concatVal = val;
                    String concatVal = "";
                    if (Double.parseDouble(val)>1000) {
                        concatVal = concatVal + val.charAt(0);
                        concatVal = concatVal + ".";
                        concatVal = concatVal + val.charAt(1);
                        concatVal = concatVal + val.charAt(2);
                        concatVal = concatVal + "E";
                        Integer lI = new Integer(val.length()-3);
                        concatVal = concatVal + lI.toString();
                        //System.out.println(concatVal);
                    } else {
                        concatVal = val;
                    }
                    
                    String intToPrint = "";
                    int sigCount = 0;
                    boolean startSig = false;
                    if (val.indexOf("E")<0) {
                        for (int j=0; j<val.length(); j++) {
                            if (val.charAt(j)=='0' && j==0) {
                                intToPrint = intToPrint + "0";
                            } else if (val.charAt(j)=='0' && startSig==false) {
                                intToPrint = intToPrint + "0";
                            } else if (val.charAt(j)=='.') {
                                intToPrint = intToPrint + ".";
                            } else if (sigCount==sigFig) {
                                break;
                            } else {
                                startSig = true;
                                sigCount++;
                                intToPrint = intToPrint + val.charAt(j);
                            }
                        }
                    } else {
                        intToPrint = val;
                    }*/

                    // Layout of the search results
                    out.println("<TR><TD><A href=Identifier.jsp?ID="+(String)pD.get(0)+"&Interactions="+Interactions+"&LR=400&modules="+modules+" title=\"View Protein Details\">"+(String)pD.get(1)+"</A></TD>");
                    out.println("<TD><A href=Identifier.jsp?ID="+(String)pD.get(2)+"&Interactions="+Interactions+"&LR=400&modules="+modules+" title=\"View Protein Details\">"+(String)pD.get(3)+"</A></TD>");
                    out.println("<TD>" + concatVal + "</TD>");
                    out.println("<TD>");
                    for (int j=0; j<e.length(); j++) {
                        if (e.charAt(j) == 'b') {
                            out.println("<a href=http://bond.unleashedinformatics.com/Action?textquery="+Uniprot_ID+"><img src=\"images/bind_logo.png\" border=\"0\"></a>");
                        } else if (e.charAt(j) == 'd') {
                            out.println("<a href=http://dip.doe-mbi.ucla.edu/dip/Search.cgi?SM=3&AC="+Uniprot_ID+"&Search2=Query%20DIP><img src=\"images/dip_logo.png\" border=\"0\"></a>");
                        } else if (e.charAt(j) == 'h') {
                            out.println("<a href=http://www.hprd.org/protein/"+HPRD_ID+" title=\"Link to HPRD\"><img src=\"images/HPRDlogo.png\" border=\"0\"></a>");
                        } else if (e.charAt(j) == 'o') {
                            out.println("<a href=\"http://ophid.utoronto.ca/ophidv2.201/ForwardingServlet?proteins="+Uniprot_ID+"&inputFormat=SWISSPROT_ID&outputFormat=htmlOutput&ophidVersion=1.71&ophidOrganism=HUMAN\"><B> O </B></a>");
                        }
                    }
                    out.println("</TD></TR>");
                }
                    
                dbLinks.close();
                
                out.println("</tbody></TABLE></div><BR>");
                out.println("<h4>Key to Databases</h4>");
                out.println("<OL>");
                out.println("<li><img src=\"images/bind_logo.png\" border=\"0\"> - <a href=http://www.bind.ca/ title=\"Link to BIND\">BIND</a>");
                out.println("<li><img src=\"images/dip_logo.png\" border=\"0\"> - <a href=http://dip.doe-mbi.ucla.edu/ title=\"Link to DIP\">DIP</a>");
                out.println("<li><img src=\"images/HPRDlogo.png\" border=\"0\"> - <a href=http://www.hprd.org/ title=\"Link to HPRD\">HPRD</a>");
                out.println("<li><B> O </B> - <a href=\"http://ophid.utoronto.ca/ophidv2.201/index.jsp\" title=\"Link to OPHID\">OPHID\n</OL>\n</p>");
                out.println("</DIV>");
                
                
                //Close the db connection
                statement.close();
                connection.close();
            } catch (SQLException msg) {
                out.println("SQL error 1:<p>"+msg.getMessage()+"</p>");
                out.println("SQL error 2:<p>");
                msg.printStackTrace();
                out.println("</p>");
            }
            %>
            <br>
        </div>
        
        <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
