/* Course: CSC409 Advanced Java Programming
 * Unit 8: Simple CORBA program - IDL interface, servant, server (POA + naming service), client.
 * CORBA (org.omg.*) and idlj/orbd were removed from the JDK in Java 11, so use JDK 8
 * (or the GlassFish ORB jars). The IDL file Hello.idl is:
 *     module HelloApp { interface Hello { string sayHello(in string name); long add(in long a, in long b); }; };
 * Steps: idlj -fall Hello.idl   (generates package HelloApp: Hello, HelloHelper, HelloPOA, ...)
 *        javac aj_corba_hello.java HelloApp/*.java
 *        start orbd -ORBInitialPort 1050    then   java aj_corba_hello server   and   java aj_corba_hello client
 */
import HelloApp.Hello;
import HelloApp.HelloHelper;
import HelloApp.HelloPOA;
import org.omg.CORBA.ORB;
import org.omg.CosNaming.NameComponent;
import org.omg.CosNaming.NamingContextExt;
import org.omg.CosNaming.NamingContextExtHelper;
import org.omg.PortableServer.POA;
import org.omg.PortableServer.POAHelper;

class aj_corba_hello {
    // Servant: implements the operations of the IDL interface (extends the generated skeleton)
    static class HelloServant extends HelloPOA {
        @Override
        public String sayHello(String name) {
            return "Hello, " + name + ", from the CORBA server";
        }

        @Override
        public int add(int a, int b) {                 // IDL long = Java int
            return a + b;
        }
    }

    static void server(ORB orb) throws Exception {
        // Activate the Portable Object Adapter, register the servant, get an object reference
        POA rootPoa = POAHelper.narrow(orb.resolve_initial_references("RootPOA"));
        rootPoa.the_POAManager().activate();
        org.omg.CORBA.Object ref = rootPoa.servant_to_reference(new HelloServant());
        Hello href = HelloHelper.narrow(ref);

        // Bind the reference in the naming service under the name "Hello"
        NamingContextExt naming = NamingContextExtHelper.narrow(orb.resolve_initial_references("NameService"));
        NameComponent[] path = naming.to_name("Hello");
        naming.rebind(path, href);
        System.out.println("CORBA server ready; IOR: " + orb.object_to_string(href).substring(0, 40) + "...");
        orb.run();                                       // wait for client requests
    }

    static void client(ORB orb) throws Exception {
        NamingContextExt naming = NamingContextExtHelper.narrow(orb.resolve_initial_references("NameService"));
        Hello hello = HelloHelper.narrow(naming.resolve_str("Hello"));   // narrow = checked cast
        System.out.println(hello.sayHello("Student"));
        System.out.println("15 + 27 = " + hello.add(15, 27));
    }

    public static void main(String[] args) throws Exception {
        String[] orbArgs = {"-ORBInitialPort", "1050", "-ORBInitialHost", "localhost"};
        ORB orb = ORB.init(orbArgs, null);
        if (args.length > 0 && args[0].equals("server")) {
            server(orb);
        } else {
            client(orb);
        }
    }
}
