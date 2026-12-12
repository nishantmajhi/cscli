/* Course: CSC409 Advanced Java Programming
 * Unit 8: RMI - remote interface, remote object (server), registry and client.
 * Calculator extends Remote; CalculatorImpl extends UnicastRemoteObject; the server binds
 * it in the RMI registry and the client looks it up and calls it through a stub.
 * Run server: java aj_rmi_calculator.java server      (registry on port 1099)
 * Run client: java aj_rmi_calculator.java client [host]   (in another terminal)
 * Demo of both in one JVM: java aj_rmi_calculator.java
 */
import java.rmi.Remote;
import java.rmi.RemoteException;
import java.rmi.registry.LocateRegistry;
import java.rmi.registry.Registry;
import java.rmi.server.UnicastRemoteObject;
import java.time.LocalTime;

class aj_rmi_calculator {
    // 1. Remote interface: every remote method throws RemoteException
    public interface Calculator extends Remote {
        int add(int a, int b) throws RemoteException;
        int subtract(int a, int b) throws RemoteException;
        double divide(double a, double b) throws RemoteException;
        String serverTime() throws RemoteException;
    }

    // 2. Remote object implementation; UnicastRemoteObject exports it (makes it callable)
    static class CalculatorImpl extends UnicastRemoteObject implements Calculator {
        private static final long serialVersionUID = 1L;

        CalculatorImpl() throws RemoteException {
            super();
        }

        @Override public int add(int a, int b)      { log("add"); return a + b; }
        @Override public int subtract(int a, int b) { log("subtract"); return a - b; }

        @Override
        public double divide(double a, double b) throws RemoteException {
            log("divide");
            if (b == 0) {
                throw new RemoteException("division by zero");   // travels back to the client
            }
            return a / b;
        }

        @Override public String serverTime() { log("serverTime"); return LocalTime.now().withNano(0).toString(); }

        private static void log(String method) {
            System.out.println("  [server] " + method + " called on thread " + Thread.currentThread().getName());
        }
    }

    static final String NAME = "CalculatorService";
    static final int PORT = 1099;                                // default RMI registry port

    // 3. Server: create (or locate) the registry and bind the remote object to a name
    static Registry startServer() throws RemoteException {
        Registry registry = LocateRegistry.createRegistry(PORT);
        registry.rebind(NAME, new CalculatorImpl());
        System.out.println("Server ready: '" + NAME + "' bound in the registry on port " + PORT);
        return registry;
    }

    // 4. Client: look up the stub and call methods as if they were local
    static void runClient(String host) throws Exception {
        Registry registry = LocateRegistry.getRegistry(host, PORT);
        Calculator calc = (Calculator) registry.lookup(NAME);
        System.out.println("Client got stub of class " + calc.getClass().getName());
        System.out.println("12 + 30 = " + calc.add(12, 30));
        System.out.println("12 - 30 = " + calc.subtract(12, 30));
        System.out.println("22 / 7  = " + calc.divide(22, 7));
        System.out.println("Server time: " + calc.serverTime());
        try {
            calc.divide(1, 0);
        } catch (RemoteException e) {
            System.out.println("Remote exception: " + e.getMessage());
        }
    }

    public static void main(String[] args) throws Exception {
        String mode = args.length > 0 ? args[0] : "demo";
        if (mode.equals("server")) {
            startServer();                                       // RMI threads keep the JVM alive
        } else if (mode.equals("client")) {
            runClient(args.length > 1 ? args[1] : "localhost");
        } else {
            Registry registry = startServer();
            runClient("localhost");
            UnicastRemoteObject.unexportObject(registry, true);   // let the JVM exit
            System.exit(0);
        }
    }
}
