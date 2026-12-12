/* Course: CSC478 Distributed Networking
 * Unit 1: Agent-based computing model - a mobile agent that migrates between hosts
 * The agent (a Serializable object with code + state) is sent over TCP to each host on
 * its itinerary, runs there against local data (cheapest price of a product), and carries
 * its accumulated state on to the next host, finally returning home with the result.
 * Compare: client-server would need one request/reply per host from the client.
 * Run: java dn_mobile_agent.java   (three agent hosts on local ports in one JVM)
 */
import java.io.*;
import java.net.ServerSocket;
import java.net.Socket;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

class dn_mobile_agent {
    // The agent: its fields (state) travel with it; its run() executes at each host
    static class PriceAgent implements Serializable {
        private static final long serialVersionUID = 1L;
        final String product;
        final ArrayList<Integer> itinerary;            // ports of the hosts still to visit
        final ArrayList<String> visited = new ArrayList<>();   // ArrayList is Serializable
        String bestShop = null;
        int bestPrice = Integer.MAX_VALUE;

        PriceAgent(String product, List<Integer> itinerary) {
            this.product = product;
            this.itinerary = new ArrayList<>(itinerary);
        }

        void runAt(String hostName, Map<String, Integer> localCatalogue) {
            visited.add(hostName);
            Integer price = localCatalogue.get(product);
            System.out.println("  agent running at " + hostName + ": price of " + product + " = "
                    + (price == null ? "not sold" : price));
            if (price != null && price < bestPrice) {
                bestPrice = price;
                bestShop = hostName;
            }
        }
    }

    static void migrate(PriceAgent agent, int port) throws IOException {
        try (Socket s = new Socket("localhost", port);
             ObjectOutputStream out = new ObjectOutputStream(s.getOutputStream())) {
            out.writeObject(agent);                   // serialize code reference + state
        }
    }

    // An agent host: receives agents, runs them, forwards them to their next stop
    static void host(ServerSocket server, String name, Map<String, Integer> catalogue, int homePort) {
        try (Socket s = server.accept();
             ObjectInputStream in = new ObjectInputStream(s.getInputStream())) {
            PriceAgent agent = (PriceAgent) in.readObject();
            agent.runAt(name, catalogue);
            int next = agent.itinerary.isEmpty() ? homePort : agent.itinerary.remove(0);
            migrate(agent, next);
        } catch (IOException | ClassNotFoundException e) {
            System.out.println(name + ": " + e);
        }
    }

    public static void main(String[] args) throws Exception {
        String[] names = {"shop-kathmandu", "shop-pokhara", "shop-biratnagar"};
        List<Map<String, Integer>> catalogues = new ArrayList<>();
        int[][] prices = {{55000, 1200}, {53500, 1300}, {54200, 1100}};
        for (int[] p : prices) {
            Map<String, Integer> m = new HashMap<>();
            m.put("laptop", p[0]);
            m.put("keyboard", p[1]);
            catalogues.add(m);
        }

        ServerSocket home = new ServerSocket(0);
        List<ServerSocket> servers = new ArrayList<>();
        List<Integer> ports = new ArrayList<>();
        for (int i = 0; i < names.length; i++) {
            ServerSocket ss = new ServerSocket(0);
            servers.add(ss);
            ports.add(ss.getLocalPort());
        }
        for (int i = 0; i < names.length; i++) {
            final int k = i;
            new Thread(() -> host(servers.get(k), names[k], catalogues.get(k), home.getLocalPort())).start();
        }

        // Home waits for the agent to come back
        CompletableFuture<PriceAgent> back = CompletableFuture.supplyAsync(() -> {
            try (Socket s = home.accept(); ObjectInputStream in = new ObjectInputStream(s.getInputStream())) {
                return (PriceAgent) in.readObject();
            } catch (IOException | ClassNotFoundException e) {
                throw new UncheckedIOException(new IOException(e));
            }
        });

        List<Integer> itinerary = new ArrayList<>(ports);
        PriceAgent agent = new PriceAgent("laptop", itinerary.subList(1, itinerary.size()));
        System.out.println("Home dispatches the agent to " + names[0]);
        migrate(agent, itinerary.get(0));

        PriceAgent result = back.get();
        System.out.println("Agent returned home after visiting " + result.visited);
        System.out.println("Cheapest laptop: Rs " + result.bestPrice + " at " + result.bestShop
                + " (one round trip per host, and the network connection to home was not needed meanwhile)");
        home.close();
        for (ServerSocket s : servers) s.close();
    }
}
