/* Course: CSC478 Distributed Networking
 * Unit 3: Remote Method Invocation - a bank server with remote objects and callbacks
 * Shows the difference between passing a Serializable object (copied by value) and a
 * Remote object (passed by reference as a stub): the client exports a listener that
 * the server calls back whenever any balance changes.
 * Run server: java dn_rmi_bank.java server      client: java dn_rmi_bank.java client [host]
 * Both in one JVM: java dn_rmi_bank.java   (registry on port 1099)
 */
import java.io.Serializable;
import java.rmi.Remote;
import java.rmi.RemoteException;
import java.rmi.registry.LocateRegistry;
import java.rmi.registry.Registry;
import java.rmi.server.UnicastRemoteObject;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;

class dn_rmi_bank {
    // Passed BY VALUE: serialized and copied to the other JVM
    public static class Statement implements Serializable {
        private static final long serialVersionUID = 1L;
        final String account;
        final long balance;
        final long timestamp = System.currentTimeMillis();

        Statement(String account, long balance) {
            this.account = account;
            this.balance = balance;
        }

        @Override public String toString() { return account + ": Rs " + balance; }
    }

    // Passed BY REFERENCE: the server gets a stub and calls back into the client
    public interface BalanceListener extends Remote {
        void balanceChanged(String account, long newBalance) throws RemoteException;
    }

    public interface Bank extends Remote {
        void open(String account, long initial) throws RemoteException;
        void deposit(String account, long amount) throws RemoteException;
        void withdraw(String account, long amount) throws RemoteException;
        Statement statement(String account) throws RemoteException;
        void addListener(BalanceListener l) throws RemoteException;
    }

    static class BankImpl extends UnicastRemoteObject implements Bank {
        private static final long serialVersionUID = 1L;
        private final Map<String, Long> accounts = new ConcurrentHashMap<>();
        private final List<BalanceListener> listeners = new CopyOnWriteArrayList<>();

        BankImpl() throws RemoteException { super(); }

        @Override public synchronized void open(String a, long initial) { accounts.put(a, initial); notifyListeners(a); }

        @Override
        public synchronized void deposit(String a, long amount) throws RemoteException {
            if (!accounts.containsKey(a)) throw new RemoteException("unknown account " + a);
            accounts.merge(a, amount, Long::sum);
            notifyListeners(a);
        }

        @Override
        public synchronized void withdraw(String a, long amount) throws RemoteException {
            Long bal = accounts.get(a);
            if (bal == null) throw new RemoteException("unknown account " + a);
            if (bal < amount) throw new RemoteException("insufficient funds in " + a);
            accounts.put(a, bal - amount);
            notifyListeners(a);
        }

        @Override
        public Statement statement(String a) throws RemoteException {
            Long bal = accounts.get(a);
            if (bal == null) throw new RemoteException("unknown account " + a);
            return new Statement(a, bal);
        }

        @Override public void addListener(BalanceListener l) { listeners.add(l); }

        private void notifyListeners(String a) {
            for (BalanceListener l : listeners) {
                try {
                    l.balanceChanged(a, accounts.get(a));                 // remote callback
                } catch (RemoteException e) {
                    listeners.remove(l);                                  // client gone: drop it
                }
            }
        }
    }

    static class PrintingListener extends UnicastRemoteObject implements BalanceListener {
        private static final long serialVersionUID = 1L;
        PrintingListener() throws RemoteException { super(); }

        @Override
        public void balanceChanged(String account, long newBalance) {
            System.out.println("  [client callback] " + account + " is now Rs " + newBalance);
        }
    }

    static Registry startServer() throws RemoteException {
        Registry r = LocateRegistry.createRegistry(1099);
        r.rebind("Bank", new BankImpl());
        System.out.println("Bank server bound as 'Bank' on port 1099");
        return r;
    }

    static void runClient(String host) throws Exception {
        Bank bank = (Bank) LocateRegistry.getRegistry(host, 1099).lookup("Bank");
        PrintingListener listener = new PrintingListener();
        bank.addListener(listener);                                       // stub of our object goes to the server
        bank.open("ram", 1000);
        bank.open("sita", 500);
        bank.deposit("ram", 250);
        bank.withdraw("sita", 200);
        try {
            bank.withdraw("sita", 10_000);
        } catch (RemoteException e) {
            System.out.println("Withdraw failed: " + e.getCause().getMessage());
        }
        Statement s = bank.statement("ram");                              // a local copy
        System.out.println("Statement (copied by value): " + s + " class " + s.getClass().getSimpleName());
        UnicastRemoteObject.unexportObject(listener, true);
    }

    public static void main(String[] args) throws Exception {
        String mode = args.length > 0 ? args[0] : "demo";
        if (mode.equals("server")) {
            startServer();
        } else if (mode.equals("client")) {
            runClient(args.length > 1 ? args[1] : "localhost");
        } else {
            Registry r = startServer();
            runClient("localhost");
            UnicastRemoteObject.unexportObject(r, true);
            System.exit(0);
        }
    }
}
