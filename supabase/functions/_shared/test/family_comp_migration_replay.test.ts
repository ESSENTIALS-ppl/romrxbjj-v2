import { assertEquals } from "jsr:@std/assert@1";

const root = new URL("../../../../", import.meta.url);
const unapplied = new URL("./supabase/unapplied/", root);
const BIN = "/usr/lib/postgresql/17/bin";

function sh(cmd: string[], env?: Record<string, string>): { ok: boolean; out: string } {
  const p = new Deno.Command(cmd[0], { args: cmd.slice(1), stdout: "piped", stderr: "piped", env });
  const r = p.outputSync();
  const out = new TextDecoder().decode(r.stdout) + new TextDecoder().decode(r.stderr);
  return { ok: r.success, out };
}

Deno.test({
  name: "family_comp migration, seed, guard, and seed revert replay on a local Postgres",
  sanitizeResources: false,
  sanitizeOps: false,
  fn() {
    if (!sh(["test", "-x", `${BIN}/initdb`]).ok) {
      throw new Error("initdb not available; cannot replay the unapplied SQL");
    }
    const dir = Deno.makeTempDirSync({ prefix: "family-comp-pg-" });
    const port = String(56000 + (crypto.getRandomValues(new Uint16Array(1))[0] % 2000));
    const init = sh([`${BIN}/initdb`, "-D", dir, "-A", "trust", "--no-sync", "--encoding=UTF8", "--locale=C"]);
    if (!init.ok) throw new Error(`initdb failed: ${init.out}`);
    const sockdir = Deno.makeTempDirSync({ prefix: "family-comp-sock-" });
    const start = sh([`${BIN}/pg_ctl`, "-D", dir, "-o", `-p ${port} -k ${sockdir}`, "-l", `${dir}/pg.log`, "start"]);
    if (!start.ok) {
      const log = Deno.readTextFileSync(`${dir}/pg.log`);
      throw new Error(`pg_ctl start failed: ${start.out}\n${log}`);
    }
    const env = { PGHOST: sockdir, PGPORT: port, PGUSER: Deno.env.get("USER") ?? "box", PGDATABASE: "postgres" };
    const psql = (sql: string) => sh([`${BIN}/psql`, "-v", "ON_ERROR_STOP=1", "-X", "-q", "-t", "-A", "-c", sql], env);
    try {
      const stub = psql(`
        CREATE ROLE anon NOLOGIN;
        CREATE ROLE authenticated NOLOGIN;
        CREATE ROLE service_role NOLOGIN BYPASSRLS;
        CREATE TABLE public.users (
          id uuid PRIMARY KEY,
          base_status text,
          base_expiry timestamptz,
          base_canceled_at timestamptz,
          base_cancel_at_period_end boolean,
          base_stripe_subscription_id text,
          stripe_subscription_id text
        );
      `);
      if (!stub.ok) throw new Error(`stub schema failed: ${stub.out}`);

      const mig = Deno.readTextFileSync(new URL("./20261130234000_family_comp.sql", unapplied));
      const seed = Deno.readTextFileSync(new URL("./20261130234001_family_comp_seed.sql", unapplied));
      const seedRevert = Deno.readTextFileSync(new URL("./20261130234001_family_comp_seed.revert.sql", unapplied));
      const revert = Deno.readTextFileSync(new URL("./20261130234000_family_comp.revert.sql", unapplied));
      const u1 = "64356ecc-07f3-469a-820c-460ce0c01bba";
      const u2 = "f6fc91d5-692f-48a0-9602-76ddeeeeaa80";
      const u3 = "aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee";
      const ins = psql(`INSERT INTO public.users (id, base_status, base_expiry, base_canceled_at, base_cancel_at_period_end, base_stripe_subscription_id, stripe_subscription_id)
        VALUES
          ('${u1}', 'active', '2027-07-07 00:00:00+00', NULL, false, NULL, NULL),
          ('${u2}', 'active', '2027-07-07 00:00:00+00', NULL, false, NULL, NULL),
          ('${u3}', 'active', NULL, NULL, false, NULL, NULL);`);
      if (!ins.ok) throw new Error(`user insert failed: ${ins.out}`);

      const applyMig = sh([`${BIN}/psql`, "-v", "ON_ERROR_STOP=1", "-X", "-q", "-f", new URL("./20261130234000_family_comp.sql", unapplied).pathname], env);
      if (!applyMig.ok) throw new Error(`migration failed: ${applyMig.out}\n---\n${mig.slice(0, 200)}`);
      const applySeed = sh([`${BIN}/psql`, "-v", "ON_ERROR_STOP=1", "-X", "-q", "-f", new URL("./20261130234001_family_comp_seed.sql", unapplied).pathname], env);
      if (!applySeed.ok) throw new Error(`seed failed: ${applySeed.out}`);

      const granted = psql(`SELECT count(*) FROM public.family_comp WHERE revoked_at IS NULL;`);
      assertEquals(granted.ok, true, granted.out);
      assertEquals(granted.out.trim(), "2");

      const denyStatus = psql(`UPDATE public.users SET base_status = 'canceled' WHERE id = '${u1}';`);
      assertEquals(denyStatus.ok, false);
      assertEquals(/family_comp_guard/.test(denyStatus.out), true, denyStatus.out);

      const denyExpiry = psql(`UPDATE public.users SET base_expiry = '2028-01-01 00:00:00+00' WHERE id = '${u1}';`);
      assertEquals(denyExpiry.ok, false);
      assertEquals(/family_comp_guard/.test(denyExpiry.out), true, denyExpiry.out);

      const denySub = psql(`UPDATE public.users SET base_stripe_subscription_id = 'sub_x' WHERE id = '${u1}';`);
      assertEquals(denySub.ok, false);
      assertEquals(/family_comp_guard/.test(denySub.out), true, denySub.out);

      const allowOther = psql(`UPDATE public.users SET base_status = 'canceled' WHERE id = '${u3}' RETURNING base_status;`);
      assertEquals(allowOther.ok, true, allowOther.out);
      assertEquals(allowOther.out.trim(), "canceled");

      const clearExpiry = psql(`UPDATE public.users SET base_expiry = NULL WHERE id = '${u1}' RETURNING (base_expiry IS NULL);`);
      assertEquals(clearExpiry.ok, true, clearExpiry.out);
      assertEquals(clearExpiry.out.trim(), "t");

      const applySeedRevert = sh([`${BIN}/psql`, "-v", "ON_ERROR_STOP=1", "-X", "-q", "-f", new URL("./20261130234001_family_comp_seed.revert.sql", unapplied).pathname], env);
      if (!applySeedRevert.ok) throw new Error(`seed revert failed: ${applySeedRevert.out}`);
      const left = psql(`SELECT count(*) FROM public.family_comp;`);
      assertEquals(left.out.trim(), "0", left.out);
      const afterRevoke = psql(`UPDATE public.users SET base_status = 'canceled' WHERE id = '${u1}' RETURNING base_status;`);
      assertEquals(afterRevoke.ok, true, afterRevoke.out);
      assertEquals(afterRevoke.out.trim(), "canceled");

      const applyRevert = sh([`${BIN}/psql`, "-v", "ON_ERROR_STOP=1", "-X", "-q", "-f", new URL("./20261130234000_family_comp.revert.sql", unapplied).pathname], env);
      if (!applyRevert.ok) throw new Error(`table revert failed: ${applyRevert.out}\n${revert.slice(0,120)}`);
      const gone = psql(`SELECT to_regclass('public.family_comp');`);
      assertEquals(gone.out.trim(), "", gone.out);
    } finally {
      sh([`${BIN}/pg_ctl`, "-D", dir, "-m", "fast", "stop"]);
    }
  },
});
