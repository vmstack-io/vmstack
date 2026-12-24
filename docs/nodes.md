# Nodes and VM placement

> Available from VMStack 1.4.0.

VMStack can spread student VMs over several Proxmox nodes (Pro and Unlimited). When a student deploys a VM, VMStack picks the node with the most room left, based on a **RAM budget** per node.

## Adding the nodes of a cluster

Create the Proxmox user, role and API token once (see the [README](../README.md#proxmox-api-token)). In a Proxmox cluster, users, roles and tokens are shared, so the same token works on every node.

In the admin dashboard → **Nodes**, add each node separately, with its own address and its exact Proxmox node name (`pve0`, `pve1`, …). Then link each template to a VMID on every node it should run on (see [templates.md](templates.md)).

## The RAM budget

For each node VMStack calculates:

```
budget    = (physical RAM − host reserve) × overcommit
allocated = RAM of all VMs and containers on the node
```

*Allocated* counts what Proxmox has assigned to each guest, also guests that VMStack did not create. Templates do not count. A VM that VMStack is still cloning counts at its full size, so two students who deploy at the same moment never get the same free spot.

A template fits on a node when `allocated + template RAM ≤ budget`. Of the nodes where it fits, VMStack picks the one with the largest share of its budget still free. If it fits nowhere, the student sees *"No node has room for this template (needs X GB)"*.

## Node settings

| Setting | Default | What it does |
|---|---|---|
| RAM overcommit | 1.5 | How far allocated RAM may exceed what is really free. With ballooning and KSM, VMs rarely use all their RAM at once. |
| Host reserve | 2 GB | RAM kept free for Proxmox itself. Use 4–8 GB with ZFS. |
| Stopped VMs in the RAM budget | Count all | See below. |
| Max VMStack VMs | empty (no limit) | An optional hard cap on the number of VMStack VMs on this node, for example to protect disk space. The RAM budget already decides where VMs fit. |

### Stopped VMs

Running VMs and containers always count. For stopped ones you choose:

- **Count all stopped VMs (safest).** Every stopped VM or container could be started at any moment, so it keeps its RAM reserved.
- **Count only VMStack's stopped VMs.** Students can start their own VMs at any moment, so those always count. Your own stopped VMs, such as lab servers you start yourself, are ignored until you start them. Use this on nodes that also hold many of your own VMs that are usually off.

### Choosing an overcommit

| Situation | Overcommit |
|---|---|
| Most VMs run at the same time (a class starts all VMs at once) | 1.0 – 1.5 |
| Normal school lab, ballooning and KSM enabled | 1.5 (default) |
| Many VMs on the node are usually stopped | 2 – 3, or count only VMStack's stopped VMs |

When in doubt, keep 1.5. A node that is a little too careful is better than one that runs out of RAM at the start of a lesson.

## The RAM budget column

The **Nodes** page shows, for each node, the allocated RAM against its budget, how much is free and how many VMs still fit (for example *room for 1–3 VMs*: one of the largest template, three of the smallest). Click **ⓘ** for the count per template and any tips.

| Colour | Meaning |
|---|---|
| Green | Room left, less than 80 % of the budget allocated |
| Orange | Room left, but 80 % or more allocated |
| Red | No template fits anymore (*Full*), or the node is over its budget |

If a node shows *Full* while little of its RAM is really in use, the ⓘ says so: most allocated RAM then belongs to stopped VMs. Raise the overcommit, or count only VMStack's stopped VMs.

## Permissions

VMStack needs its role on `/` (the whole cluster): it clones templates into new VMIDs and reads the RAM of every guest to calculate the budget. VMStack only starts, stops and deletes VMs that it created itself.
