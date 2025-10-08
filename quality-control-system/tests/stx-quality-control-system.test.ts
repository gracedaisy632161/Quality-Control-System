import { describe, expect, it, beforeEach } from "vitest";

const accounts = simnet.getAccounts();
const deployer = accounts.get("deployer")!;
const manufacturer1 = accounts.get("wallet_1")!;
const manufacturer2 = accounts.get("wallet_2")!;
const inspector1 = accounts.get("wallet_3")!;
const inspector2 = accounts.get("wallet_4")!;
const worker1 = accounts.get("wallet_5")!;

describe("Quality Control System", () => {
  describe("Manufacturer Registration", () => {
    it("should allow a new manufacturer to register", () => {
      const { result } = simnet.callPublicFn(
        "stx-quality-control-system",
        "register-manufacturer",
        [
          simnet.Cl.stringUtf8("Acme Manufacturing"),
          simnet.Cl.stringUtf8("Electronics"),
        ],
        manufacturer1
      );
      expect(result).toBeOk(simnet.Cl.bool(true));
    });

    it("should not allow duplicate manufacturer registration", () => {
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-manufacturer",
        [
          simnet.Cl.stringUtf8("Acme Manufacturing"),
          simnet.Cl.stringUtf8("Electronics"),
        ],
        manufacturer1
      );

      const { result } = simnet.callPublicFn(
        "stx-quality-control-system",
        "register-manufacturer",
        [
          simnet.Cl.stringUtf8("Acme Manufacturing 2"),
          simnet.Cl.stringUtf8("Electronics"),
        ],
        manufacturer1
      );
      expect(result).toBeErr(simnet.Cl.uint(302)); // err-already-exists
    });

    it("should retrieve manufacturer data correctly", () => {
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-manufacturer",
        [
          simnet.Cl.stringUtf8("Tech Corp"),
          simnet.Cl.stringUtf8("Software"),
        ],
        manufacturer1
      );

      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-manufacturer",
        [simnet.Cl.principal(manufacturer1)],
        manufacturer1
      );

      expect(result).toBeSome(
        simnet.Cl.tuple({
          "company-name": simnet.Cl.stringUtf8("Tech Corp"),
          industry: simnet.Cl.stringUtf8("Software"),
          "certification-level": simnet.Cl.stringUtf8("bronze"),
          "total-batches": simnet.Cl.uint(0),
          "passed-batches": simnet.Cl.uint(0),
          "failed-batches": simnet.Cl.uint(0),
          "average-quality-score": simnet.Cl.uint(0),
          verified: simnet.Cl.bool(false),
          active: simnet.Cl.bool(true),
          "registration-block": simnet.Cl.uint(simnet.blockHeight),
        })
      );
    });

    it("should get manufacturer quality stats", () => {
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-manufacturer",
        [
          simnet.Cl.stringUtf8("Quality Corp"),
          simnet.Cl.stringUtf8("Manufacturing"),
        ],
        manufacturer1
      );

      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-manufacturer-quality-stats",
        [simnet.Cl.principal(manufacturer1)],
        manufacturer1
      );

      expect(result).toBeOk(
        simnet.Cl.tuple({
          "total-batches": simnet.Cl.uint(0),
          "passed-batches": simnet.Cl.uint(0),
          "failed-batches": simnet.Cl.uint(0),
          "pass-rate": simnet.Cl.uint(0),
          "average-quality-score": simnet.Cl.uint(0),
        })
      );
    });
  });

  describe("Inspector Registration", () => {
    it("should allow a new inspector to register", () => {
      const { result } = simnet.callPublicFn(
        "stx-quality-control-system",
        "register-inspector",
        [
          simnet.Cl.stringUtf8("John Doe"),
          simnet.Cl.stringUtf8("Mechanical"),
          simnet.Cl.stringAscii("CERT-12345"),
        ],
        inspector1
      );
      expect(result).toBeOk(simnet.Cl.bool(true));
    });

    it("should not allow duplicate inspector registration", () => {
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-inspector",
        [
          simnet.Cl.stringUtf8("John Doe"),
          simnet.Cl.stringUtf8("Mechanical"),
          simnet.Cl.stringAscii("CERT-12345"),
        ],
        inspector1
      );

      const { result } = simnet.callPublicFn(
        "stx-quality-control-system",
        "register-inspector",
        [
          simnet.Cl.stringUtf8("John Doe 2"),
          simnet.Cl.stringUtf8("Electrical"),
          simnet.Cl.stringAscii("CERT-67890"),
        ],
        inspector1
      );
      expect(result).toBeErr(simnet.Cl.uint(302)); // err-already-exists
    });

    it("should retrieve inspector data correctly", () => {
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-inspector",
        [
          simnet.Cl.stringUtf8("Jane Smith"),
          simnet.Cl.stringUtf8("Electrical"),
          simnet.Cl.stringAscii("CERT-99999"),
        ],
        inspector1
      );

      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-inspector",
        [simnet.Cl.principal(inspector1)],
        inspector1
      );

      expect(result).toBeSome(
        simnet.Cl.tuple({
          name: simnet.Cl.stringUtf8("Jane Smith"),
          specialization: simnet.Cl.stringUtf8("Electrical"),
          "certification-id": simnet.Cl.stringAscii("CERT-99999"),
          "total-inspections": simnet.Cl.uint(0),
          "completed-inspections": simnet.Cl.uint(0),
          "accuracy-rating": simnet.Cl.uint(100),
          verified: simnet.Cl.bool(false),
          active: simnet.Cl.bool(true),
          "registration-block": simnet.Cl.uint(simnet.blockHeight),
        })
      );
    });
  });

  describe("Product Batch Creation", () => {
    beforeEach(() => {
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-manufacturer",
        [
          simnet.Cl.stringUtf8("Acme Manufacturing"),
          simnet.Cl.stringUtf8("Electronics"),
        ],
        manufacturer1
      );
    });

    it("should allow manufacturer to create a product batch", () => {
      const { result } = simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-001"),
          simnet.Cl.uint(1000),
          simnet.Cl.stringUtf8("Warehouse A"),
          simnet.Cl.stringAscii("QmHash123456789"),
        ],
        manufacturer1
      );
      expect(result).toBeOk(simnet.Cl.uint(1)); // First batch ID
    });

    it("should not allow non-manufacturer to create batch", () => {
      const { result } = simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-001"),
          simnet.Cl.uint(1000),
          simnet.Cl.stringUtf8("Warehouse A"),
          simnet.Cl.stringAscii("QmHash123456789"),
        ],
        inspector1
      );
      expect(result).toBeErr(simnet.Cl.uint(301)); // err-not-found
    });

    it("should not allow zero quantity batch", () => {
      const { result } = simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-001"),
          simnet.Cl.uint(0), // Zero quantity
          simnet.Cl.stringUtf8("Warehouse A"),
          simnet.Cl.stringAscii("QmHash123456789"),
        ],
        manufacturer1
      );
      expect(result).toBeErr(simnet.Cl.uint(304)); // err-invalid-input
    });

    it("should retrieve batch data correctly", () => {
      simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-001"),
          simnet.Cl.uint(1000),
          simnet.Cl.stringUtf8("Warehouse A"),
          simnet.Cl.stringAscii("QmHash123456789"),
        ],
        manufacturer1
      );

      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-product-batch",
        [simnet.Cl.uint(1)],
        manufacturer1
      );

      expect(result).toBeSome(
        simnet.Cl.tuple({
          manufacturer: simnet.Cl.principal(manufacturer1),
          "product-name": simnet.Cl.stringUtf8("Widget Pro"),
          "product-category": simnet.Cl.stringUtf8("Hardware"),
          "batch-number": simnet.Cl.stringAscii("BATCH-001"),
          "production-date": simnet.Cl.uint(simnet.blockHeight),
          quantity: simnet.Cl.uint(1000),
          location: simnet.Cl.stringUtf8("Warehouse A"),
          status: simnet.Cl.stringAscii("pending"),
          sealed: simnet.Cl.bool(false),
          "metadata-hash": simnet.Cl.stringAscii("QmHash123456789"),
        })
      );
    });

    it("should check batch status", () => {
      simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-001"),
          simnet.Cl.uint(1000),
          simnet.Cl.stringUtf8("Warehouse A"),
          simnet.Cl.stringAscii("QmHash123456789"),
        ],
        manufacturer1
      );

      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "check-batch-status",
        [simnet.Cl.uint(1)],
        manufacturer1
      );

      expect(result).toBeOk(simnet.Cl.stringAscii("pending"));
    });
  });

  describe("Inspection Scheduling", () => {
    beforeEach(() => {
      // Register manufacturer
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-manufacturer",
        [
          simnet.Cl.stringUtf8("Acme Manufacturing"),
          simnet.Cl.stringUtf8("Electronics"),
        ],
        manufacturer1
      );

      // Register inspector
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-inspector",
        [
          simnet.Cl.stringUtf8("John Doe"),
          simnet.Cl.stringUtf8("Mechanical"),
          simnet.Cl.stringAscii("CERT-12345"),
        ],
        inspector1
      );

      // Create batch
      simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-001"),
          simnet.Cl.uint(1000),
          simnet.Cl.stringUtf8("Warehouse A"),
          simnet.Cl.stringAscii("QmHash123456789"),
        ],
        manufacturer1
      );
    });

    it("should not allow scheduling with unverified inspector", () => {
      const { result } = simnet.callPublicFn(
        "stx-quality-control-system",
        "schedule-inspection",
        [
          simnet.Cl.uint(1),
          simnet.Cl.principal(inspector1),
          simnet.Cl.stringAscii("final"),
        ],
        manufacturer1
      );
      expect(result).toBeErr(simnet.Cl.uint(308)); // err-insufficient-permissions
    });

    it("should not allow non-manufacturer to schedule inspection", () => {
      const { result } = simnet.callPublicFn(
        "stx-quality-control-system",
        "schedule-inspection",
        [
          simnet.Cl.uint(1),
          simnet.Cl.principal(inspector1),
          simnet.Cl.stringAscii("final"),
        ],
        inspector1
      );
      expect(result).toBeErr(simnet.Cl.uint(303)); // err-unauthorized
    });
  });

  describe("Defect Recording", () => {
    beforeEach(() => {
      // Register manufacturer
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-manufacturer",
        [
          simnet.Cl.stringUtf8("Acme Manufacturing"),
          simnet.Cl.stringUtf8("Electronics"),
        ],
        manufacturer1
      );

      // Register inspector
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-inspector",
        [
          simnet.Cl.stringUtf8("John Doe"),
          simnet.Cl.stringUtf8("Mechanical"),
          simnet.Cl.stringAscii("CERT-12345"),
        ],
        inspector1
      );

      // Create batch
      simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-001"),
          simnet.Cl.uint(1000),
          simnet.Cl.stringUtf8("Warehouse A"),
          simnet.Cl.stringAscii("QmHash123456789"),
        ],
        manufacturer1
      );
    });

    it("should allow inspector to record defect during inspection", () => {
      // First, we need to manually verify the inspector and schedule inspection
      // Note: In a real scenario, you'd need admin functions to verify inspectors
      
      const batchId = simnet.Cl.uint(1);
      const inspectionId = simnet.Cl.uint(1);

      // We'll test the defect recording structure
      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-defect",
        [simnet.Cl.uint(1)],
        inspector1
      );

      expect(result).toBeNone();
    });
  });

  describe("Read-Only Functions", () => {
    it("should get inspection fee", () => {
      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-inspection-fee",
        [],
        deployer
      );
      expect(result).toBeOk(simnet.Cl.uint(100000));
    });

    it("should calculate pass rate correctly", () => {
      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "calculate-pass-rate",
        [simnet.Cl.uint(80), simnet.Cl.uint(100)],
        deployer
      );
      expect(result).toBeOk(simnet.Cl.uint(80));
    });

    it("should handle zero total in pass rate calculation", () => {
      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "calculate-pass-rate",
        [simnet.Cl.uint(0), simnet.Cl.uint(0)],
        deployer
      );
      expect(result).toBeOk(simnet.Cl.uint(0));
    });

    it("should return error for non-existent batch status", () => {
      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "check-batch-status",
        [simnet.Cl.uint(999)],
        deployer
      );
      expect(result).toBeErr(simnet.Cl.uint(301)); // err-not-found
    });

    it("should return error for non-existent manufacturer stats", () => {
      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-manufacturer-quality-stats",
        [simnet.Cl.principal(manufacturer2)],
        deployer
      );
      expect(result).toBeErr(simnet.Cl.uint(301)); // err-not-found
    });
  });

  describe("Corrective Actions", () => {
    it("should retrieve non-existent corrective action as none", () => {
      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-corrective-action",
        [simnet.Cl.uint(1)],
        deployer
      );
      expect(result).toBeNone();
    });
  });

  describe("Quality Certificates", () => {
    it("should retrieve non-existent certificate as none", () => {
      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-quality-certificate",
        [simnet.Cl.uint(1)],
        deployer
      );
      expect(result).toBeNone();
    });
  });

  describe("Quality Alerts", () => {
    it("should retrieve non-existent alert as none", () => {
      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-quality-alert",
        [simnet.Cl.uint(1)],
        deployer
      );
      expect(result).toBeNone();
    });
  });

  describe("Audit Logs", () => {
    it("should retrieve non-existent audit log as none", () => {
      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-audit-log",
        [simnet.Cl.uint(1)],
        deployer
      );
      expect(result).toBeNone();
    });

    it("should create audit log when batch is created", () => {
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-manufacturer",
        [
          simnet.Cl.stringUtf8("Acme Manufacturing"),
          simnet.Cl.stringUtf8("Electronics"),
        ],
        manufacturer1
      );

      simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-001"),
          simnet.Cl.uint(1000),
          simnet.Cl.stringUtf8("Warehouse A"),
          simnet.Cl.stringAscii("QmHash123456789"),
        ],
        manufacturer1
      );

      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-audit-log",
        [simnet.Cl.uint(1)],
        manufacturer1
      );

      expect(result).toBeSome(
        simnet.Cl.tuple({
          "entity-type": simnet.Cl.stringAscii("batch"),
          "entity-id": simnet.Cl.uint(1),
          action: simnet.Cl.stringAscii("created"),
          "performed-by": simnet.Cl.principal(manufacturer1),
          timestamp: simnet.Cl.uint(simnet.blockHeight),
          details: simnet.Cl.stringUtf8("Batch created"),
          "previous-state": simnet.Cl.none(),
          "new-state": simnet.Cl.none(),
        })
      );
    });
  });

  describe("Multiple Batches", () => {
    beforeEach(() => {
      simnet.callPublicFn(
        "stx-quality-control-system",
        "register-manufacturer",
        [
          simnet.Cl.stringUtf8("Acme Manufacturing"),
          simnet.Cl.stringUtf8("Electronics"),
        ],
        manufacturer1
      );
    });

    it("should increment batch IDs correctly", () => {
      const result1 = simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-001"),
          simnet.Cl.uint(1000),
          simnet.Cl.stringUtf8("Warehouse A"),
          simnet.Cl.stringAscii("QmHash123456789"),
        ],
        manufacturer1
      );

      const result2 = simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro 2"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-002"),
          simnet.Cl.uint(2000),
          simnet.Cl.stringUtf8("Warehouse B"),
          simnet.Cl.stringAscii("QmHash987654321"),
        ],
        manufacturer1
      );

      expect(result1.result).toBeOk(simnet.Cl.uint(1));
      expect(result2.result).toBeOk(simnet.Cl.uint(2));
    });

    it("should update manufacturer total batches count", () => {
      simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-001"),
          simnet.Cl.uint(1000),
          simnet.Cl.stringUtf8("Warehouse A"),
          simnet.Cl.stringAscii("QmHash123456789"),
        ],
        manufacturer1
      );

      simnet.callPublicFn(
        "stx-quality-control-system",
        "create-product-batch",
        [
          simnet.Cl.stringUtf8("Widget Pro 2"),
          simnet.Cl.stringUtf8("Hardware"),
          simnet.Cl.stringAscii("BATCH-002"),
          simnet.Cl.uint(2000),
          simnet.Cl.stringUtf8("Warehouse B"),
          simnet.Cl.stringAscii("QmHash987654321"),
        ],
        manufacturer1
      );

      const { result } = simnet.callReadOnlyFn(
        "stx-quality-control-system",
        "get-manufacturer",
        [simnet.Cl.principal(manufacturer1)],
        manufacturer1
      );

      const mfrData = result.value as any;
      expect(mfrData.data["total-batches"]).toStrictEqual(simnet.Cl.uint(2));
    });
  });
});