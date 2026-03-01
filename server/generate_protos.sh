#!/bin/bash
# Manually generate protobuf files to workaround maven plugin issues with spaces in paths

# Configuration
# Path to the server directory (where this script lives)
SERVER_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROTO_SRC_DIR="$SERVER_DIR/../proto"
# Use a local directory to bypass permission issues with target_dist
TARGET_BASE="${PROTO_DEST_DIR:-$SERVER_DIR/target_dist}"
GEN_SRC_DIR="$TARGET_BASE/generated-sources/protobuf/java"

echo "Using PROTO_SRC_DIR: $PROTO_SRC_DIR"
echo "Using GEN_SRC_DIR: $GEN_SRC_DIR"

# Use a /tmp staging dir to bypass macOS xattr EPERM on subdirectory creation
TMP_GEN_DIR="/tmp/racecoordinator_proto_gen"
rm -rf "$TMP_GEN_DIR"
mkdir -p "$TMP_GEN_DIR"

# Ensure the real output directory exists (best effort)
mkdir -p "$GEN_SRC_DIR" 2>/dev/null || true

# If the real output dir is NOT writeable, we will generate to /tmp and copy back
if [ ! -w "$GEN_SRC_DIR" ] && [ ! -d "$GEN_SRC_DIR" ]; then
    echo "Warning: $GEN_SRC_DIR is not writeable, using /tmp staging"
    ACTIVE_GEN_DIR="$TMP_GEN_DIR"
else
    # If directory exists and is writeable, clean it
    if [ -d "$GEN_SRC_DIR" ]; then
        echo "Cleaning existing generated sources..."
        rm -rf "$GEN_SRC_DIR"/*
    fi
    ACTIVE_GEN_DIR="$GEN_SRC_DIR"
fi

    # Find protoc (check hardcoded path from maven plugin first)
    REAL_HOME=$(eval echo ~$USER)
    MAVEN_PROTOC="$REAL_HOME/.m2/repository/com/google/protobuf/protoc/3.25.1/protoc-3.25.1-osx-x86_64.exe"
    # Try to find it in target_dist as well
PLUGIN_PROTOC="$SERVER_DIR/target_dist/protoc-plugins/protoc-3.25.1-osx-x86_64.exe"
# Local writable copy
PROTOC_EXE="$TARGET_BASE/protoc_local.exe"

if [ ! -f "$PROTOC_EXE" ]; then
    if [ -f "$MAVEN_PROTOC" ]; then
        echo "Copying protoc from maven repository: $MAVEN_PROTOC"
        cp "$MAVEN_PROTOC" "$PROTOC_EXE"
        chmod +x "$PROTOC_EXE"
    elif [ -f "$PLUGIN_PROTOC" ]; then
        echo "Copying protoc from plugin directory: $PLUGIN_PROTOC"
        cp "$PLUGIN_PROTOC" "$PROTOC_EXE"
        chmod +x "$PROTOC_EXE"
    else
        echo "Protoc executable not found. Please ensure it is installed or run mvn protobuf:compile manually."
        # Don't try to run mvn here as it's known to fail in this environment
        # exit 1 
    fi
fi

if [ -f "$PROTOC_EXE" ]; then
    echo "Generating protobuf files using $PROTOC_EXE..."
    # Generate each proto file, searching recursively
    find "$PROTO_SRC_DIR" -name "*.proto" | while read proto_file; do
        echo "Processing $proto_file..."
        "$PROTOC_EXE" --proto_path="$PROTO_SRC_DIR" --java_out="$ACTIVE_GEN_DIR" "$proto_file"
        if [ $? -ne 0 ]; then
            echo "Error generating $proto_file"
            exit 1
        fi
    done
    chmod -R u+rw "$ACTIVE_GEN_DIR"

    # If we staged to /tmp, copy results back to the real destination
    if [ "$ACTIVE_GEN_DIR" != "$GEN_SRC_DIR" ]; then
        echo "Copying generated files from $ACTIVE_GEN_DIR to $GEN_SRC_DIR..."
        cp -R "$ACTIVE_GEN_DIR/" "$GEN_SRC_DIR/"
    fi

    echo "Protobuf generation successful."
else
    # Fallback to system protoc
    if command -v protoc >/dev/null 2>&1; then
        echo "Using system protoc..."
        find "$PROTO_SRC_DIR" -name "*.proto" | while read proto_file; do
            echo "Processing $proto_file..."
            protoc --proto_path="$PROTO_SRC_DIR" --java_out="$ACTIVE_GEN_DIR" "$proto_file"
            if [ $? -ne 0 ]; then
                echo "Error generating $proto_file"
                exit 1
            fi
        done
        if [ "$ACTIVE_GEN_DIR" != "$GEN_SRC_DIR" ]; then
            echo "Copying generated files from $ACTIVE_GEN_DIR to $GEN_SRC_DIR..."
            cp -R "$ACTIVE_GEN_DIR/" "$GEN_SRC_DIR/"
        fi
        echo "Protobuf generation successful (via system protoc)."
    else
        echo "Error: protoc not found. Please ensure it is installed or run mvn protobuf:compile manually."
        exit 1
    fi
fi
