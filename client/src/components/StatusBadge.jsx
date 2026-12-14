import React from "react";

export default function StatusBadge({ isActive }) {
  return (
    <span className={isActive ? "badge badge-ok" : "badge badge-out"}>
      {isActive ? "Active" : "Inactive"}
    </span>
  );
}
