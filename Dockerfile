# ─────────────────────────────────────────────────────────────────────────────
# Omokai Part 2 image (core pipeline + multi-robot formations).
#
# SPACE NOTE — this is designed to "extend" Part 1 without a second full copy:
# the base + apt + pip layers below are BYTE-IDENTICAL to Part 1's Dockerfile.
# Docker caches layers by their exact command, so if you already built the Part 1
# image on this machine, Docker REUSES those heavy layers here instead of
# rebuilding/re-storing them. The only NEW disk this image adds is the small
# Part-2 delta (teleop, and the rebuilt workspace). The image is still fully
# standalone, so an examiner can build it from a fresh clone.
#
# It does NOT auto-launch: it starts and stays alive; you open terminals into it
# (docker compose exec ros bash) and run the Part 1 or Part 2 launches (see README).
# ─────────────────────────────────────────────────────────────────────────────
FROM ros:jazzy-ros-base
ENV DEBIAN_FRONTEND=noninteractive

# ══ IDENTICAL TO PART 1 (keep byte-for-byte so Docker reuses Part 1's layers) ══
RUN apt-get update && apt-get install -y --no-install-recommends \
      ros-jazzy-ros-gz \
      ros-jazzy-turtlebot3 \
      ros-jazzy-turtlebot3-msgs \
      ros-jazzy-turtlebot3-simulations \
      ros-jazzy-navigation2 \
      ros-jazzy-nav2-bringup \
      ros-jazzy-slam-toolbox \
      ros-jazzy-rviz2 \
      xterm curl python3-pip \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install --no-cache-dir --break-system-packages \
      "pydantic>=2.0" "ollama>=0.3.0"
# ══ END identical-to-Part-1 block ═════════════════════════════════════════════

# ── Part 2 extra (new, small layer): keyboard teleop for driving robots ──
RUN apt-get update && apt-get install -y --no-install-recommends \
      ros-jazzy-teleop-twist-keyboard \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /ws
# All packages, INCLUDING our vendored tb3_multi_robot (our fork of
# github.com/arshadlab/tb3_multi_robot -- see src/tb3_multi_robot/OMOKAI_CHANGES.md).
COPY src/ /ws/src/

# Build the whole workspace.
RUN . /opt/ros/jazzy/setup.sh && colcon build --symlink-install

# Make every interactive shell (incl. `docker compose exec ros bash`) have ROS 2
# and the workspace sourced automatically. The entrypoint only sources for the
# main process; exec'd shells don't run it, so we add it to root's .bashrc too.
RUN echo "source /opt/ros/jazzy/setup.bash" >> /root/.bashrc && \
    echo "source /ws/install/setup.bash"   >> /root/.bashrc

# Runtime environment.
ENV TURTLEBOT3_MODEL=burger \
    LLM_MODEL=qwen2.5:3b \
    OLLAMA_HOST=http://ollama:11434 \
    LIBGL_ALWAYS_SOFTWARE=1 \
    QT_X11_NO_MITSHM=1

COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
# Keep the container alive so you exec terminals in and launch manually.
CMD ["sleep", "infinity"]
