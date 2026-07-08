# Our changes to tb3_multi_robot

This package is a **vendored fork** of
[github.com/arshadlab/tb3_multi_robot](https://github.com/arshadlab/tb3_multi_robot)
by Arshad Mehmood (License: **Apache 2.0** — see `package.xml`). The upstream
project's own documentation is kept unchanged in **`UPSTREAM_README.md`**.

We include it directly in `src/` (rather than cloning it at build time) so the
build needs no network and always uses this exact, tested version.

## What we changed and why

- **`models/turtlebot3_burger/model.sdf`** — `odom_publisher_frequency` raised
  **5 → 30 Hz**. Nav2's controller/costmap need fresh odometry transforms; at
  5 Hz the transform was stale during motion, which smeared the local costmap.

- **`launch/tb3_nav2.launch.py`** — added a **per-robot AMCL auto-seed**. The
  upstream params ship with `set_initial_pose: false`, so AMCL never localized on
  its own. We publish each robot's known spawn pose (from `config/robots.yaml`) to
  `/<namespace>/initialpose` a few seconds after startup, so every robot localizes
  automatically with no manual "2D Pose Estimate."

- **`launch/tb3_world.launch.py`** — adapted for ROS 2 Jazzy / Gazebo Harmonic
  (e.g. `robot_description` passed via `ParameterValue(...)`), plus in-file notes
  from debugging the per-robot TF setup.

## How it's used here
The formation pipeline (`omokai_bringup/formation.launch.py` +
`formation_coordinator`) drives the `/<namespace>/follow_waypoints` actions that
this package's per-robot Nav2 stacks expose. See the repository root README,
Section 1d ("Part 2"), for the launch order.
