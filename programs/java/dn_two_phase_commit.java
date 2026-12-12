/* Course: CSC478 Distributed Networking
 * Unit 6: Reliability - atomic commitment with the two-phase commit (2PC) protocol
 * Phase 1: the coordinator sends PREPARE; each participant votes YES (after writing a
 * prepared record to its log) or NO. Phase 2: COMMIT only if all voted YES, else ABORT.
 * Scenarios: all agree, one votes NO, and a participant that does not answer (timeout).
 * Participants are threads; votes come back through futures with a timeout.
 * Run: java dn_two_phase_commit.java
 */
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.*;

class dn_two_phase_commit {
    enum Behaviour { YES, NO, SILENT }

    static class Participant {
        final String name;
        final Behaviour behaviour;
        final List<String> log = new ArrayList<>();       // the participant's stable log
        String state = "INIT";

        Participant(String name, Behaviour behaviour) {
            this.name = name;
            this.behaviour = behaviour;
        }

        boolean prepare() throws InterruptedException {
            if (behaviour == Behaviour.SILENT) {
                Thread.sleep(5_000);                          // crashed / partitioned: never answers in time
            }
            boolean yes = behaviour == Behaviour.YES;
            log.add(yes ? "PREPARED" : "ABORT");               // force the vote to the log before replying
            state = yes ? "READY" : "ABORTED";
            return yes;
        }

        void decide(boolean commit) {
            if (state.equals("ABORTED")) {
                return;                                       // voted NO: already aborted on its own
            }
            log.add(commit ? "COMMIT" : "ABORT");
            state = commit ? "COMMITTED" : "ABORTED";
        }
    }

    static void run(String title, Behaviour... behaviours) throws InterruptedException {
        System.out.println("=== " + title);
        List<Participant> ps = new ArrayList<>();
        for (int i = 0; i < behaviours.length; i++) ps.add(new Participant("bank" + (i + 1), behaviours[i]));
        ExecutorService net = Executors.newCachedThreadPool(r -> {
            Thread t = new Thread(r);
            t.setDaemon(true);                                // let the JVM exit despite a silent node
            return t;
        });
        List<String> coordinatorLog = new ArrayList<>();

        // Phase 1: voting
        coordinatorLog.add("BEGIN");
        List<Future<Boolean>> votes = new ArrayList<>();
        for (Participant p : ps) votes.add(net.submit(p::prepare));
        boolean allYes = true;
        for (int i = 0; i < ps.size(); i++) {
            String vote;
            try {
                boolean v = votes.get(i).get(500, TimeUnit.MILLISECONDS);
                vote = v ? "YES" : "NO";
                allYes &= v;
            } catch (TimeoutException e) {
                vote = "TIMEOUT (treated as NO)";
                allYes = false;
            } catch (ExecutionException e) {
                vote = "ERROR";
                allYes = false;
            }
            System.out.println("  phase 1: " + ps.get(i).name + " votes " + vote);
        }

        // Phase 2: decision (logged first, then sent to everyone reachable)
        coordinatorLog.add(allYes ? "COMMIT" : "ABORT");
        System.out.println("  phase 2: coordinator decides " + (allYes ? "GLOBAL COMMIT" : "GLOBAL ABORT"));
        for (Participant p : ps) {
            if (p.behaviour != Behaviour.SILENT) {
                p.decide(allYes);
            }
        }
        for (Participant p : ps) {
            System.out.println("    " + p.name + " state=" + p.state + " log=" + p.log
                    + (p.behaviour == Behaviour.SILENT ? "  <- will ask the coordinator after recovery" : ""));
        }
        System.out.println("  coordinator log=" + coordinatorLog + "\n");
        net.shutdownNow();
    }

    public static void main(String[] args) throws InterruptedException {
        run("All participants vote YES", Behaviour.YES, Behaviour.YES, Behaviour.YES);
        run("bank2 votes NO (e.g. insufficient balance)", Behaviour.YES, Behaviour.NO, Behaviour.YES);
        run("bank3 does not answer", Behaviour.YES, Behaviour.YES, Behaviour.SILENT);
        System.out.println("A READY participant must wait for the decision (blocking), which is 2PC's weakness;");
        System.out.println("three-phase commit adds a PRE-COMMIT phase to reduce blocking.");
    }
}
