<%@page contentType="text/html"%>
<%@page pageEncoding="UTF-8"%>
<%@ page language="java" %>
<%@page import="java.sql.*" %>
<%@ page import="java.text.Collator.*" %>

<jsp:useBean id="mth" scope="session" class="PIPs.SigFig" />
<jsp:useBean id="sanitize" scope="session" class="PIPs.sanitizeInput" />

<jsp:include page="header.txt" />

    <%
    //Tests that the modules required for connecting to a server are present.
    try {
        Class.forName("com.mysql.jdbc.Driver");
    } catch(ClassNotFoundException msg) {
        out.println("Error loading driver: " + msg.getMessage());
    }
    
    //Marks the connection to the server
    try {
        Connection connection = DriverManager.getConnection("jdbc:mysql://" + System.getenv("DB_HOST") + ":" + System.getenv("DB_PORT") + "/" + System.getenv("DB_NAME") + "?allowPublicKeyRetrieval=true&useSSL=false", System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
        Statement statement = connection.createStatement();
        
        //ResultSet rs = statement.executeQuery("select count(ID) from Protein");
        //while (rs.next()) {
        //    String c = rs.getString("count(ID)");
        //    out.println("No. of rows in db: "+c+"<br>");
        //}
        
        
        //Loads all of the variables that are required for use over the whole of the script
        
        String prot_ID = sanitize.cleanProtID(request.getParameter("Prot"));
        String interaction = request.getParameter("Interactions");
        String usrLR = sanitize.cleanLR(request.getParameter("LR"));
        //String usrLR_check = request.getParameter("LR_check");
        String modUsr = sanitize.cleanMod(request.getParameter("Modules_check"));
        String sqlQuery;
        String datasetID;
        String minLR;
        String name = "";
        String protID = "";
        boolean modules = false;
        
        
        //out.println("interactions: "+interaction+"<br>");
        //out.println("prot_ID: "+prot_ID+"<br>");
        //out.println("usrLR: "+usrLR+"<br>");
        //out.println("modUsr: "+modUsr+"<br>");
        
        if (prot_ID != null && prot_ID.length() > 0) {
            interaction = "Prot";
        } else if (request.getParameter("Prot").length() > 0) {
            interaction = "Prot";
            prot_ID = "0";
        } else {
            interaction = "All";
        }
        
        //Sets the Likelihood Ratio dependent on if a user has entered one or not
        if (usrLR != null) {
            minLR = usrLR;
        } else {
            minLR = "400";
        }
        //out.println("<br>minLR: " + minLR);
        
        //Does the user want all of the LR values or not?
        if (modUsr.compareTo("off")==0) {
            sqlQuery = "select p1.Name, p1.ID, p2.Name, p2.ID, format(Total_score,0) ";
        } else {
            sqlQuery = "select p1.Name, p1.ID, p2.Name, p2.ID, truncate(Expression_score,2), truncate(Ortho_score,2), truncate(Combined_score,2), truncate(Transitive_score,2), format(Total_score,0) ";
            modules = true;
        }
        
        //out.println(sqlQuery);
        
        //Which dataset to use dependent on the LR value
        int comp1 = minLR.compareTo("400");
        //out.println("<br>minLR: "+minLR+" comp2:"+comp1);
        if (comp1 < 0) {
            datasetID = "6";
        } else {
            datasetID = "7";
        }
        
        //Which interactions are to be listed, All or is a Protein listed
        if (interaction.compareTo("All") == 0) {
            sqlQuery = sqlQuery.concat("from WWWInteractionPredictions, Protein as p1, Protein as p2 where Protein1_ID = p1.ID and Protein2_ID = p2.ID and Total_score > "+minLR+" order by Total_score desc");
        } else if (interaction.compareTo("Prot") == 0) { 
            //A protein has been specified, check the Acession and name in the Protein table
            String protName = prot_ID;
            String sqlProtFind1 = "select ID, Name from Protein where Name = \""+protName+"\" or Accession = \""+protName+"\"";
            ResultSet rsProt = statement.executeQuery(sqlProtFind1);
            int rsSize = 0;
            while (rsProt.next()) {
                protID = rsProt.getString("ID");
                name = rsProt.getString("Name");
                rsSize = rsSize + 1;
                //out.println("<br>"+rsSize+" rsProt1");
                //out.println("<br>protID: "+protID);
            }
	    if (rsSize == 0) {
		//out.println("Entered Other_Accession loop.");
                //If the Prot is not in the Protein tabel check the other acession numbers.
                String sqlProtFind2 = "select Protein_ID, Name from Other_Accession as o, Protein where ID = Protein_ID and o.Accession = \""+protName+"\"";
                rsProt = statement.executeQuery(sqlProtFind2);
                rsSize = 0;
		//out.println("Still in the loop.");
		//rsProt.next();
		//out.println(rsProt.getString("Protein_ID"));
                while (rsProt.next()) {
		    //out.println("Getting the results of the search");
                    protID = rsProt.getString("Protein_ID");
                    //out.println(protID);<h2><a href=$home>return to search page</a></h2>
                    name = rsProt.getString("Name");
                    rsSize = rsSize + 1;
                    //out.println("<br>"+rsSize+" rsProt2");
                }
            }
            rsProt.close();
	    //out.println("<br>rsSize: "+rsSize);
            sqlQuery = sqlQuery.concat("from WWWInteractionPredictions, Protein as p1, Protein as p2 where ((p1.ID<\""+protID+"\" and p2.ID=\""+protID+"\") or p1.ID = \""+protID+"\") and Protein1_ID = p1.ID and Protein2_ID = p2.ID and Total_score > "+minLR+" order by Total_score desc");
        }
        
        //Execute complete SQL query
        //out.println("<br>Total Query: "+sqlQuery+";");
        ResultSet rs = statement.executeQuery(sqlQuery);
        rs.last();
        //out.print("<br>Test to ID no. rows in result table: "+rs.getRow());
        if (rs.getRow() != 0) {
            rs.first();
            out.println("<div class=\"interactions\">");
            if (protID.length() > 0) {
                out.println("<h3><B>Predicted interactions involving protein "+name+" ("+prot_ID+") that score above a likelihood ratio of "+minLR+"</B></h3>");
            } else {
                out.println("<h3><B>Predicted interactions above a likelihood ratio of "+minLR+"</B></h3>");
            }
        
            out.println("(Click on the protein names for links to other databases)<br>");
            out.println("<br><TABLE border=\"1\">");
            
            //Table layout
            if (modules == true) {
                out.println("<TR><TH rowspan=\"2\">Protein 1<TH rowspan=\"2\">Protein 2");
                out.println("<TH colspan=\"4\">Likelihood ratios of individual modules");
                out.println("<TH rowspan=\"2\">Total likelihood ratio");
                out.println("<TR><TH>Expression<TH>Orthology<TH>Combined<TH>Transitive</TR>");
            } else {
                out.println("<TR><TH>Protein 1<TH>Protein 2");
                out.println("<TH>Total likelihood ratio</TR>");
            }
            
            String modPer = "off";
            if (modules == true) {
                modPer = "on";
            }
            
            String concatVal, val;
            double ln, lr;
            
            // Layout of the search results
            out.println("<TR><TH><A href=Identifier.jsp?ID="+rs.getString(2)+"&Interactions="+interaction+"&LR="+minLR+"&modules="+modPer+" title=\"View Protein Details\">"+rs.getString(1)+"</A>");
            out.println("<TH><A href=Identifier.jsp?ID="+rs.getString(4)+"&Interactions="+interaction+"&LR="+minLR+"&modules="+modPer+" title=\"View Protein Details\">"+rs.getString(3)+"</A>");
            if (modules == true) {
                lr = rs.getDouble("truncate(Expression_score,2)");
                if (lr>=1000) {
                    ln = ((lr/10)%1)*10;
                    ln = lr - ln;
                } else if (lr>=100) {
                    ln = lr%1;
                    ln = lr - ln;
                } else {
                    ln = lr;
                }
                out.println("<TD>"+ln);
                lr = rs.getDouble("truncate(Ortho_score,2)");
                if (lr>=1000) {
                    ln = ((lr/10)%1)*10;
                    ln = lr - ln;
                } else if (lr>=100) {
                    ln = lr%1;
                    ln = lr - ln;
                } else {
                    ln = lr;
                }
                out.println("<TD>"+ln);
                lr = rs.getDouble("truncate(Combined_score,2)");
                if (lr>=1000) {
                    ln = ((lr/10)%1)*10;
                    ln = lr - ln;
                } else if (lr>=100) {
                    ln = lr%1;
                    ln = lr - ln;
                } else {
                    ln = lr;
                }
                out.println("<TD>"+ln);
                lr = rs.getDouble("truncate(Transitive_score,2)");
                if (lr>=1000) {
                    ln = ((lr/100)%1)*100;
                    ln = lr - ln;
                } else if (lr>=100) {
                    ln = lr%1;
                    ln = lr - ln;
                } else {
                    ln = lr;
                }
                out.println("<TD>"+ln);
            }
            
            val = rs.getString("format(Total_score,0)");
            String concatInt = "";
            for (int i=0; i<val.length(); i++) {
                if (val.charAt(i)!=',') {
                    concatInt = concatInt + val.charAt(i);
                }
            }
            val = concatInt;
            concatVal = "";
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
            
            while (rs.next()) {
                out.println("<TR><TH><A href=Identifier.jsp?ID="+rs.getString(2)+"&Interactions="+interaction+"&LR="+minLR+"&modules="+modPer+" title=\"View Interactions\">"+rs.getString(1)+"</A></TH>");
                out.println("<TH><A href=Identifier.jsp?ID="+rs.getString(4)+"&Interactions="+interaction+"&LR="+minLR+"&modules="+modPer+" title=\"View Interactions\">"+rs.getString(3)+"</A></TH>");
                if (modules == true) {
                        lr = rs.getDouble("truncate(Expression_score,2)");
                    if (lr>=1000) {
                        ln = ((lr/10)%1)*10;
                        ln = lr - ln;
                    } else if (lr>=100) {
                        ln = lr%1;
                        ln = lr - ln;
                    } else {
                        ln = lr;
                    }
                    out.println("<TD>"+ln);
                    lr = rs.getDouble("truncate(Ortho_score,2)");
                    if (lr>=1000) {
                        ln = ((lr/10)%1)*10;
                        ln = lr - ln;
                    } else if (lr>=100) {
                        ln = lr%1;
                        ln = lr - ln;
                    } else {
                        ln = lr;
                    }
                    out.println("<TD>"+ln);
                    lr = rs.getDouble("truncate(Combined_score,2)");
                    if (lr>=1000) {
                        ln = ((lr/10)%1)*10;
                        ln = lr - ln;
                    } else if (lr>=100) {
                        ln = lr%1;
                        ln = lr - ln;
                    } else {
                        ln = lr;
                    }
                    out.println("<TD>"+ln);
                    lr = rs.getDouble("truncate(Transitive_score,2)");
                    if (lr>=1000) {
                        ln = ((lr/100)%1)*100;
                        ln = lr - ln;
                    } else if (lr>=100) {
                        ln = lr%1;
                        ln = lr - ln;
                    } else {
                        ln = lr;
                    }
                    out.println("<TD>"+ln);
                }
                
                val = rs.getString("format(Total_score,0)");
                concatInt = "";
                for (int i=0; i<val.length(); i++) {
                    if (val.charAt(i)!=',') {
                        concatInt = concatInt + val.charAt(i);
                    }
                }
                val = concatInt;
                
                concatVal = "";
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
                
                out.println("<TD>"+concatVal+"</TD></TR>");
            }
            out.println("</TABLE><BR></DIV>");
            rs.close();

            
        } else {
            //No proteins found
            out.println("<div class=\"interactions\">");
            out.println("<p>The protein \"" + request.getParameter("Prot") + "\" has not been found</p>");
            out.println("<p>Please check that the protein name/identifier that you have entered is correct</p>");
            out.println("<p><a href=index.jsp>return to search page</a></p></div>");
            //out.println("SQL error 2:<p>"+msg.getMessage()+"</p>");
        }
        
        //Close the connection
        statement.close();
        connection.close();
    } catch (SQLException msg) {
        out.println("SQL error 1:<p>"+msg.getMessage()+"</p>");
    }
    %>
    <br>
    </body>
</html>
