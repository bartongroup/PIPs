<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java" %>
<%@ page import="java.lang.String" %>
<%@ page import="java.io.*" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import = "java.util.*" %>
<%@ page import = "java.util.regex.*" %>
<%@ page import = "java.util.Collections" %>

<%-- 
    Document   : commonInteractions
    Created on : 03-Sep-2008, 16:34:15
    Author     : mmcdowall
--%>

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
                
                String dbCheck = request.getParameter("db");
                String db = "all";
                if (dbCheck.equals("hprd")) {
                    db = "hprd";
                } else if (dbCheck.equals("dip")) {
                    db = "dip";
                } else if (dbCheck.equals("bind")) {
                    db = "bind";
                } else if (dbCheck.equals("ophid")) {
                    db = "ophid";
                } else {
                    db = "all";
                }
                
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
                log.println(date + "\t" + ipAddressString + "\tcommonInteractions.jsp\t" + db);
                log.close();
                
                String sqlSearch = "";
                String evidence = "";
                
                //String Uniprot_ID = "";
                //String HPRD_ID = "";
                
                //Set up query
                ResultSet dbLinks, dbScores;
                /*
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
                */
                
                out.println("<A href=dbStats.jsp title=\"Back to Statistics\"><<< Back to Statistics</A><br>");
                
                if (db.compareTo("bind") == 0) {
                    db = db;
                    //if(p1.ID=\""+protID+"\", p1.ID, p2.ID), if(p1.ID=\""+protID+"\", p1.Name, p2.Name), if(p1.ID=\""+protID+"\", p2.ID, p1.ID), if(p1.ID=\""+protID+"\", p2.Name, p1.Name)
                    //sqlSearch = "select distinct p1.ID, p1.Name, p1.Accession, p2.ID, p2.Name, p2.Accession, w.Total_score from Interaction as i, WWWInteractionPredictions as w, Protein as p1, Protein as p2 where ((i.Protein1_ID=w.Protein1_ID and i.Protein2_ID=w.Protein2_ID) or (i.Protein1_ID=w.Protein2_ID and i.Protein2_ID=w.Protein1_ID)) and p1.ID=w.Protein1_ID and p2.ID=w.Protein2_ID and i.Source=\"BIND\" and i.Date=\"2006-04-12\" and w.Total_score>=400 order by w.Total_score desc;";
                    sqlSearch = "select distinct p1.ID, p1.Name, p1.Accession, p2.ID, p2.Name, p2.Accession, wi.Total_score from (select w1.Protein1_ID, w1.Protein2_ID, w1.Total_score from Interaction as i1, WWWInteractionPredictions as w1 where i1.Protein1_ID=w1.Protein1_ID and i1.Protein2_ID=w1.Protein2_ID and i1.Source=\"BIND\" and i1.Date=\"2006-04-12\" and w1.Total_score>=400 UNION ALL select w2.Protein1_ID, w2.Protein2_ID, w2.Total_score from Interaction as i2, WWWInteractionPredictions as w2 where i2.Protein1_ID=w2.Protein2_ID and i2.Protein2_ID=w2.Protein1_ID and i2.Source=\"BIND\" and i2.Date=\"2006-04-12\" and w2.Total_score>=400) as wi, Protein as p1, Protein as p2 where p1.ID=wi.Protein1_ID and p2.ID=wi.Protein2_ID order by wi.Total_score desc;";
                    //evidence = "<img src=\"images/bind_logo.png\" border=\"0\" title=\"BIND\">";
                    out.println("<h3>Interactions common to the PIPs database and BIND</h3>");
                } else if (db.compareTo("dip") == 0) {
                    db = db;
                    //sqlSearch = "select distinct p1.ID, p1.Name, p1.Accession, p2.ID, p2.Name, p2.Accession, w.Total_score from Interaction as i, WWWInteractionPredictions as w, Protein as p1, Protein as p2 where ((i.Protein1_ID=w.Protein1_ID and i.Protein2_ID=w.Protein2_ID) or (i.Protein1_ID=w.Protein2_ID and i.Protein2_ID=w.Protein1_ID)) and p1.ID=w.Protein1_ID and p2.ID=w.Protein2_ID and i.Source=\"DIP\" and i.Date=\"2006-04-06\" and w.Total_score>=400 order by w.Total_score desc;";
                    sqlSearch = "select distinct p1.ID, p1.Name, p1.Accession, p2.ID, p2.Name, p2.Accession, wi.Total_score from (select w1.Protein1_ID, w1.Protein2_ID, w1.Total_score from Interaction as i1, WWWInteractionPredictions as w1 where i1.Protein1_ID=w1.Protein1_ID and i1.Protein2_ID=w1.Protein2_ID and i1.Source=\"DIP\" and i1.Date=\"2006-04-06\" and w1.Total_score>=400 UNION ALL select w2.Protein1_ID, w2.Protein2_ID, w2.Total_score from Interaction as i2, WWWInteractionPredictions as w2 where i2.Protein1_ID=w2.Protein2_ID and i2.Protein2_ID=w2.Protein1_ID and i2.Source=\"DIP\" and i2.Date=\"2006-04-06\" and w2.Total_score>=400) as wi, Protein as p1, Protein as p2 where p1.ID=wi.Protein1_ID and p2.ID=wi.Protein2_ID order by wi.Total_score desc;";
                    //evidence = "<a href=http://dip.doe-mbi.ucla.edu/dip/Search.cgi?SM=3&AC="+Uniprot_ID+"&Search2=Query%20DIP title=\"Link to DIP\"><img src=\"images/dip_logo.png\" border=\"0\"></a>";
                    out.println("<h3>Interactions common to the PIPs database and DIP</h3>");
                } else if (db.compareTo("hprd") == 0) {
                    db = db;
                    //sqlSearch = "select distinct p1.ID, p1.Name, p1.Accession, p2.ID, p2.Name, p2.Accession, w.Total_score from Interaction as i, WWWInteractionPredictions as w, Protein as p1, Protein as p2 where ((i.Protein1_ID=w.Protein1_ID and i.Protein2_ID=w.Protein2_ID) or (i.Protein1_ID=w.Protein2_ID and i.Protein2_ID=w.Protein1_ID)) and p1.ID=w.Protein1_ID and p2.ID=w.Protein2_ID and i.Source=\"HPRD\" and i.Date=\"2006-07-12\" and w.Total_score>=400 order by w.Total_score desc;";
                    sqlSearch = "select distinct p1.ID, p1.Name, p1.Accession, p2.ID, p2.Name, p2.Accession, wi.Total_score from (select w1.Protein1_ID, w1.Protein2_ID, w1.Total_score from Interaction as i1, WWWInteractionPredictions as w1 where i1.Protein1_ID=w1.Protein1_ID and i1.Protein2_ID=w1.Protein2_ID and i1.Source=\"HPRD\" and i1.Date=\"2006-07-12\" and w1.Total_score>=400 UNION ALL select w2.Protein1_ID, w2.Protein2_ID, w2.Total_score from Interaction as i2, WWWInteractionPredictions as w2 where i2.Protein1_ID=w2.Protein2_ID and i2.Protein2_ID=w2.Protein1_ID and i2.Source=\"HPRD\" and i2.Date=\"2006-07-12\" and w2.Total_score>=400) as wi, Protein as p1, Protein as p2 where p1.ID=wi.Protein1_ID and p2.ID=wi.Protein2_ID order by wi.Total_score desc;";
                    //evidence = "<a href=http://www.hprd.org/protein/"+HPRD_ID+" title=\"Link to HPRD\"><img src=\"images/HPRDlogo.png\" border=\"0\"></a>";
                    out.println("<h3>Interactions common to the PIPs database and HPRD</h3>");
                } else if (db.compareTo("ophid") == 0) {
                    db = db;
                    //sqlSearch = "select distinct p1.ID, p1.Name, p1.Accession, p2.ID, p2.Name, p2.Accession, w.Total_score from Interaction as i, WWWInteractionPredictions as w, Protein as p1, Protein as p2 where ((i.Protein1_ID=w.Protein1_ID and i.Protein2_ID=w.Protein2_ID) or (i.Protein1_ID=w.Protein2_ID and i.Protein2_ID=w.Protein1_ID)) and p1.ID=w.Protein1_ID and p2.ID=w.Protein2_ID and i.Source=\"OPHID\" and i.Date=\"2006-04-06\" and w.Total_score>=400 order by w.Total_score desc;";
                    sqlSearch = "select distinct p1.ID, p1.Name, p1.Accession, p2.ID, p2.Name, p2.Accession, wi.Total_score from (select w1.Protein1_ID, w1.Protein2_ID, w1.Total_score from Interaction as i1, WWWInteractionPredictions as w1 where i1.Protein1_ID=w1.Protein1_ID and i1.Protein2_ID=w1.Protein2_ID and i1.Source=\"OPHID\" and i1.Date=\"2006-04-06\" and w1.Total_score>=400 UNION ALL select w2.Protein1_ID, w2.Protein2_ID, w2.Total_score from Interaction as i2, WWWInteractionPredictions as w2 where i2.Protein1_ID=w2.Protein2_ID and i2.Protein2_ID=w2.Protein1_ID and i2.Source=\"OPHID\" and i2.Date=\"2006-04-06\" and w2.Total_score>=400) as wi, Protein as p1, Protein as p2 where p1.ID=wi.Protein1_ID and p2.ID=wi.Protein2_ID order by wi.Total_score desc;";
                    //evidence = "<a href=http://ophid.utoronto.ca/ophid/Ppi?pname="+Uniprot_ID+"&whichproteinid=SwissProt&outputFormat=htmlOutput title=\"Link to OPHID\"><B> O </B></a>";
                    //evidence = "<a href=http://128.100.65.19/ophid/Ppi?pname="+Uniprot_ID+"&whichproteinid=SwissProt&outputFormat=htmlOutput title=\"Link to OPHID\"><B> O </B></a>";
                    out.println("<h3>Interactions common to the PIPs database and OPHID</h3>");
                } else {
                    db = "all";
                    //sqlSearch = "select distinct p1.ID, p1.Name, p1.Accession, p2.ID, p2.Name, p2.Accession, w.Total_score from Interaction as i, WWWInteractionPredictions as w, Protein as p1, Protein as p2 where ((i.Protein1_ID=w.Protein1_ID and i.Protein2_ID=w.Protein2_ID) or (i.Protein1_ID=w.Protein2_ID and i.Protein2_ID=w.Protein1_ID)) and p1.ID=w.Protein1_ID and p2.ID=w.Protein2_ID and ((i.Source=\"HPRD\" and i.Date=\"2006-07-12\") or (i.Source=\"OPHID\" and i.Date=\"2006-04-06\") or (i.Source=\"BIND\" and i.Date=\"2006-04-12\") or (i.Source=\"DIP\" and i.Date=\"2006-04-06\")) and w.Total_score>=400 order by w.Total_score desc;";
                    //sqlSearch = "select distinct p1.ID, p1.Name, p1.Accession, p2.ID, p2.Name, p2.Accession, wi.Total_score from (select * from Interaction as i1, WWWInteractionPredictions as w1  where i1.Protein1_ID=w1.Protein1_ID and i1.Protein2_ID=w1.Protein2_ID UNION ALL select * from Interaction as i2, WWWInteractionPredictions as w2 where i2.Protein1_ID=w2.Protein2_ID and i2.Protein2_ID=w2.Protein1_ID) as wi, Protein as p1, Protein as p2 where p1.ID=wi.Protein1_ID and p2.ID=wi.Protein2_ID and ((wi.Source=\"HPRD\" and wi.Date=\"2006-07-12\") or (wi.Source=\"OPHID\" and wi.Date=\"2006-04-06\") or (wi.Source=\"BIND\" and wi.Date=\"2006-04-12\") or (wi.Source=\"DIP\" and wi.Date=\"2006-04-06\")) and wi.Total_score>=400 order by wi.Total_score desc;";
                    sqlSearch = "select distinct p1.ID, p1.Name, p1.Accession, p2.ID, p2.Name, p2.Accession, wi.Total_score " +
                            "from " +
                            "(select w.Protein1_ID,w.Protein2_ID,Total_score,i.Date,Source " +
                            "from Interaction i, WWWInteractionPredictions w " +
                            "where i.Protein1_ID=w.Protein1_ID and i.Protein2_ID=w.Protein2_ID " +
                            "and ((Source=\"HPRD\" and i.Date=\"2006-07-12\") " +
                            "or (Source=\"OPHID\" and i.Date=\"2006-04-06\") " +
                            "or (Source=\"BIND\" and i.Date=\"2006-04-12\") " +
                            "or (Source=\"DIP\" and i.Date=\"2006-04-06\")) and Total_score >= 400 " +
                            "UNION ALL " +
                            "select w.Protein1_ID,w.Protein2_ID,Total_score,i.Date,Source " +
                            "from Interaction i, WWWInteractionPredictions w " +
                            "where i.Protein1_ID=w.Protein2_ID and i.Protein2_ID=w.Protein1_ID " +
                            "and ((Source=\"HPRD\" and i.Date=\"2006-07-12\") " +
                            "or (Source=\"OPHID\" and i.Date=\"2006-04-06\") " +
                            "or (Source=\"BIND\" and i.Date=\"2006-04-12\") " +
                            "or (Source=\"DIP\" and i.Date=\"2006-04-06\")) and Total_score >= 400) " +
                            "as wi , " +
                            "Protein as p1, Protein as p2 " +
                            "where p1.ID=wi.Protein1_ID and p2.ID=wi.Protein2_ID  order by wi.Total_score desc;";
                    out.println("<h3>Interactions common to the PIPs database and BIND, DIP, HPRD and OPHID</h3>");
                }
                
                //out.println("<br>");
                
                
                
                
                dbLinks = statement.executeQuery(sqlSearch);
                
                Hashtable intData = new Hashtable(1,1);
                ArrayList keyRing = new ArrayList();
                int lineCount = 0;
                int start = (pg - 1)*dv;
                int end = start + dv - 1;
                
                //out.println (start + "\t" + end + "\t" + pg + "\t" + dv);
                while (dbLinks.next()) {
                    if (lineCount>=start && lineCount<=end) {
                        ArrayList pairData = new ArrayList();
                        pairData.add((String)dbLinks.getString(1));
                        pairData.add((String)dbLinks.getString(2));
                        pairData.add((String)dbLinks.getString(3));
                        pairData.add((String)dbLinks.getString(4));
                        pairData.add((String)dbLinks.getString(5));
                        pairData.add((String)dbLinks.getString(6));

                        String label = (String)dbLinks.getString(1) + "-" + (String)dbLinks.getString(4);
                        intData.put(label, pairData);
                        keyRing.add(label);
                    }
                    lineCount++;
                }
                
                int pageCount = lineCount/dv;
                if (lineCount%dv>0) {
                    pageCount = pageCount + 1;
                }
                
                out.println("<TABLE border=\"1\" class=\"table table-sm table-bordered pips-data-table pips-legend-table\">");
                out.println("<TR><TH><b>Key</b></TH></TR>");
                out.println("<TR><TH><b>Databases</b></TH></TR>");
                out.println("<TR>\n" +
                        "   <TD>\n" +
                        "       Other databases reporting interaction:\n" +
                        "       <UL>\n" +
                        "           <li><img src=\"images/bind_logo.png\" border=\"0\"> - <a href=http://www.bind.ca/ title=\"Link to BIND\">BIND</a>\n" +
                        "           <li><img src=\"images/dip_logo.png\" border=\"0\"> - <a href=http://dip.doe-mbi.ucla.edu/ title=\"Link to DIP\">DIP</a>\n" +
                        "           <li><img src=\"images/HPRDlogo.png\" border=\"0\"> - <a href=http://www.hprd.org/ title=\"Link to HPRD\">HPRD</a>\n" +
                        "           <li><B> O </B> - <a href=http://ophid.utoronto.ca/ophid/ title=\"Link to OPHID\">OPHID\n" +
                        "       </UL>\n" +
                        "   </TD>\n" +
                        "</TR>");
                out.println("</TABLE>");
                
                out.println("<div class=\"table-responsive\"><TABLE border=\"0\" class=\"pips-pagination-table\">");
                out.println("<TR>");
                
                if (pg==start+1) {
                    out.println("<TD><p class=\"diamondG\">|< Start</p><TD>");
                } else {
                    out.println("<TD><p><A HREF=\"commonInteractions.jsp?db="+db+"&page=1&division="+dv+"\" title=\"Start Page\">|< Start</A></p><TD>");
                }
                if (pg==start+1) {
                    out.println("<TD><p class=\"diamondG\"><<< Previous</p><TD>");
                } else {
                    out.println("<TD><p><A HREF=\"commonInteractions.jsp?db="+db+"&page="+(pg-1)+"&division="+dv+"\" title=\"Previous Page\"><<< Previous</A></p><TD>");
                }
                
                int pageAdd = 1;
                int startBlock = ((pg-1)/10)*10;
                while (pageAdd < 11 && startBlock+pageAdd<=pageCount) {
                    if (startBlock+pageAdd != pg) {
                        out.println("<TD><p><A HREF=\"commonInteractions.jsp?db="+db+"&page="+(startBlock+pageAdd)+"&division="+dv+"\" title=\"Page "+(startBlock+pageAdd)+"\"> "+(startBlock+pageAdd)+" </A></p></TD>");
                    } else {
                        out.println("<TD><p class=\"diamondG\"> "+pg+" </p></TD>");
                    }
                    pageAdd++;
                }
                
                if (pg < pageCount) {
                    out.println("<TD><p><A HREF=\"commonInteractions.jsp?db="+db+"&page="+(pg+1)+"&division="+dv+"\" title=\"Next Page\">Next >>></p><TD>");
                } else {
                    out.println("<TD><p class=\"diamondG\">Next >>></p><TD>");
                }
                if (pg < pageCount) {
                    out.println("<TD><p><A HREF=\"commonInteractions.jsp?db="+db+"&page="+pageCount+"&division="+dv+"\" title=\"Go to last Page\">End >|</p><TD>");
                } else {
                    out.println("<TD><p class=\"diamondG\">End >|</p><TD>");
                }
                out.println("</TR></TABLE></div>");
                
                
                out.println("<div class=\"table-responsive\"><TABLE border=\"1\" class=\"table table-sm table-bordered table-striped pips-data-table\">");
                out.println("<thead><TR><TH>Protein 1 (<A HREF=\"help-protein.jsp\" TITLE=\"Description of Protein.\">?</A>)</TH><TH>Protein 1 Description</TH><TH>Protein 2 (<A HREF=\"help-protein.jsp\" TITLE=\"Description of Protein.\">?</A>)</TH><TH>Protein 2 Description</TH>");
                out.println("<TH>Score (<A HREF=\"help-score.jsp\" TITLE=\"Description of Score.\">?</A>)</TH>");
                out.println("<TH>Evidence (<A HREF=\"help-evidence.jsp\" TITLE=\"Description of Evidence.\">?</A>)</TH>");
                out.println("<TH>Database (<A HREF=\"help-extDatabase.jsp\" TITLE=\"Description of Database.\">?</A>)</TH></TR></thead><tbody>");
                
                Hashtable intData2 = new Hashtable(1,1);
                ArrayList keyRing2 = new ArrayList();
                int[] l = new int[keyRing.size()];
                for (int i=0; i<keyRing.size(); i++) {
                    String e = "";
                    String k = (String)keyRing.get(i);
                    ArrayList pD = (ArrayList)intData.get(k);

                    String p1 = (String)pD.get(0);
                    String p1Name = (String)pD.get(1);
                    String p1Accession = (String)pD.get(2);
                    String p1Description = (String)pD.get(2);
                    String p2 = (String)pD.get(3);
                    String p2Name = (String)pD.get(4);
                    String p2Accession = (String)pD.get(5);
                    String p2Description = (String)pD.get(5);
                    
                    ResultSet rs = statement.executeQuery("select distinct left(d.Name, 80) from DB_Object_Name as d, GOgene_association as g where g.Protein_id=\"" + p1 + "\" and d.id=g.DB_Object_Name_id;");
                    if (rs.next()) {
                        p1Description = rs.getString(1);
                    }
                    
                    rs = statement.executeQuery("select distinct left(d.Name, 80) from DB_Object_Name as d, GOgene_association as g where g.Protein_id=\"" + p2 + "\" and d.id=g.DB_Object_Name_id;");
                    if (rs.next()) {
                        p2Description = rs.getString(1);
                    }
                    
                    /*ArrayList pairData = new ArrayList();
                    pairData.add(p1);
                    pairData.add(p1Name);
                    pairData.add(p1Accession);
                    pairData.add(p2);
                    pairData.add(p2Name);
                    pairData.add(p2Accession);*/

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
                    if (dbLinks.next()) {
                        val = (String)dbLinks.getString(1);
                        String concatInt = "";
                        for (int j=0; j<val.length(); j++) {
                            if (val.charAt(j)!=',') {
                                concatInt = concatInt + val.charAt(j);
                            }
                        }
                        val = concatInt;

                    } else {
                        val = "0";
                    }
                    
                    String concatVal = "";
                    double score, ln;
                    int sigFig = 3;
                    score = Double.parseDouble(val);
                    score = score/400;
                    if (score>=1000) {
                        ln = ((score/10)%1)*10;
                        ln = score - ln;
                    } else if (score>=100) {
                        ln = score%1;
                        ln = score - ln;
                    } else {
                        ln = score;
                    }

                    String lnString = Double.toString(ln);
                    String intToPrint = "";
                    int sigCount = 0;
                    boolean startSig = false;
                    
                    concatVal = "";
                    val = Double.toString(ln);
                    //out.println(val + "\t" + ln);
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
                    } else if (ln>1000) {
                        //out.println("First Escape");
                        concatVal = val;
                    } else if (ln<1000) {
                        //out.println("1");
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
                    
                    /*if (val.length()>3) {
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
                    }*/

                    // Layout of the search results
                    out.println("<TR><TD><A href=Identifier.jsp?ID="+p1+"&Interactions=Prot&LR=1&modules=on title=\"View Protein Details\">"+p1Name+"</A></TD>");
                    out.println("<TD>" + p1Description + "</TD>");
                    out.println("<TD><A href=Identifier.jsp?ID="+p2+"&Interactions=Prot&LR=1&modules=on title=\"View Protein Details\">"+p2Name+"</A></TD>");
                    out.println("<TD>" + p2Description + "</TD>");
                    out.println("<TD>" + concatVal + "</TD>");
                    out.println("<TD><A href=\"evidence.jsp?Prot="+p1Accession+"&Prot1="+p1+"&Prot2="+p2+"&Interactions=Prot&LR=1&modules=on\" title=\"View Evidence of Interaction\">Evidence</A></TD>");
                    out.println("<TD>");
                    for (int j=0; j<e.length(); j++) {
                        if (e.charAt(j) == 'b') {
                            out.println("<img src=\"images/bind_logo.png\" border=\"0\">");
                        } else if (e.charAt(j) == 'd') {
                            out.println("<img src=\"images/dip_logo.png\" border=\"0\">");
                        } else if (e.charAt(j) == 'h') {
                            out.println("<img src=\"images/HPRDlogo.png\" border=\"0\">");
                        } else if (e.charAt(j) == 'o') {
                            out.println("<B> O </B>");
                        }
                    }
                    out.println("</TD></TR>");
                }
                    
                dbLinks.close();
                
                out.println("</tbody></TABLE></div><BR>");
                
                out.println("<div class=\"table-responsive\"><TABLE border=\"0\" class=\"pips-pagination-table\">");
                out.println("<TR>");
                
                if (pg==start+1) {
                    out.println("<TD><p class=\"diamondG\">|< Start</p><TD>");
                } else {
                    out.println("<TD><p><A HREF=\"commonInteractions.jsp?db="+db+"&page=1&division="+dv+"\" title=\"Start Page\">|< Start</A></p><TD>");
                }
                if (pg==start+1) {
                    out.println("<TD><p class=\"diamondG\"><<< Previous</p><TD>");
                } else {
                    out.println("<TD><p><A HREF=\"commonInteractions.jsp?db="+db+"&page="+(pg-1)+"&division="+dv+"\" title=\"Previous Page\"><<< Previous</A></p><TD>");
                }
                pageAdd = 1;
                startBlock = ((pg-1)/10)*10;
                while (pageAdd < 11 && startBlock+pageAdd<=pageCount) {
                    if (startBlock+pageAdd != pg) {
                        out.println("<TD><p><A HREF=\"commonInteractions.jsp?db="+db+"&page="+(startBlock+pageAdd)+"&division="+dv+"\" title=\"Page "+(startBlock+pageAdd)+"\"> "+(startBlock+pageAdd)+" </A></p></TD>");
                    } else {
                        out.println("<TD><p class=\"diamondG\"> "+pg+" </p></TD>");
                    }
                    pageAdd++;
                }
                
                if (pg < pageCount) {
                    out.println("<TD><p><A HREF=\"commonInteractions.jsp?db="+db+"&page="+(pg+1)+"&division="+dv+"\" title=\"Next Page\">Next >>></p><TD>");
                } else {
                    out.println("<TD><p class=\"diamondG\">Next >>></p><TD>");
                }
                if (pg < pageCount) {
                    out.println("<TD><p><A HREF=\"commonInteractions.jsp?db="+db+"&page="+pageCount+"&division="+dv+"\" title=\"Go to last Page\">End >|</p><TD>");
                } else {
                    out.println("<TD><p class=\"diamondG\">End >|</p><TD>");
                }
                out.println("</TR></TABLE></div><br>");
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
