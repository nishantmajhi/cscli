/* Course: CSC409 Advanced Java Programming
 * Unit 7: JSP and JavaBeans - the bean used by jsp/aj_jsp_javabean.jsp
 * A JavaBean is a public class in a package, with a public no-argument constructor and
 * private properties reached through getX()/setX() (isX() for booleans).
 * Build: javac -d <tomcat>/webapps/csc409/WEB-INF/classes aj_jsp_student_bean.java
 *        (creates WEB-INF/classes/beans/aj_jsp_student_bean.class)
 * Quick test without a server: javac -d . aj_jsp_student_bean.java && java beans.aj_jsp_student_bean
 */
package beans;

import java.io.Serializable;

public class aj_jsp_student_bean implements Serializable {   // public, so the JSP can use it
    private static final long serialVersionUID = 1L;
    private String name = "";
    private int marks;
    private String program = "BSc CSIT";

    public aj_jsp_student_bean() { }                          // required no-argument constructor

    public String getName() { return name; }
    public void setName(String name) { this.name = name == null ? "" : name.trim(); }

    public int getMarks() { return marks; }
    public void setMarks(int marks) { this.marks = Math.max(0, Math.min(100, marks)); }

    public String getProgram() { return program; }
    public void setProgram(String program) { this.program = program; }

    // Read-only derived properties (getter without a setter)
    public String getGrade() {
        if (marks >= 90) return "A+";
        if (marks >= 80) return "A";
        if (marks >= 70) return "B+";
        if (marks >= 60) return "B";
        if (marks >= 50) return "C";
        return "F";
    }

    public boolean isPassed() { return marks >= 40; }

    public static void main(String[] args) {
        aj_jsp_student_bean b = new aj_jsp_student_bean();
        b.setName("  Asha ");
        b.setMarks(87);
        System.out.println("name=" + b.getName() + " marks=" + b.getMarks() + " grade=" + b.getGrade()
                + " passed=" + b.isPassed() + " program=" + b.getProgram());
    }
}
