import { assertEquals } from "@std/assert";
import { basename } from "@std/path";
assertEquals(basename("/tmp/baf.txt"), "baf.txt");
console.log("deno-jsr-ok");
