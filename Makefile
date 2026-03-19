CXX = g++
CXXFLAGS = -fPIC --no-gnu-unique -Isrc/ -g -std=c++2b -DWLR_USE_UNSTABLE


SRC_DIR = src
OBJ_DIR = out/obj
OUT_DIR = out

SRCS = $(wildcard $(SRC_DIR)/*.cpp)
OBJS = $(patsubst $(SRC_DIR)/%.cpp, $(OBJ_DIR)/%.o, $(SRCS))
DEPS = $(patsubst $(SRC_DIR)/%.cpp, $(OBJ_DIR)/%.d, $(SRCS))

INCLUDES = $(shell pkg-config --cflags pixman-1 libdrm hyprland hyprlang)

HYPRLAND_VERSION = $(shell pkg-config --modversion hyprland 2>/dev/null || echo unknown)

TARGET = $(OUT_DIR)/hypr-darkwindow.so

all: $(TARGET)

$(TARGET): $(OBJS)
	@echo "Building against Hyprland version: $(HYPRLAND_VERSION)"
	$(CXX) -shared $^ -o $@

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.cpp $(OBJ_DIR)/%.d | $(OBJ_DIR)
	$(CXX) $(INCLUDES) $(CXXFLAGS) -MT $@ -MMD -MP -MF $(OBJ_DIR)/$*.d -c $< -o $@

$(OBJ_DIR):
	@mkdir -p $@

$(DEPS):

include $(wildcard $(DEPS))


clean:
	rm -rf $(OUT_DIR)

load: unload $(TARGET)
	hyprctl plugin load $(shell pwd)/$(TARGET)

unload:
	hyprctl plugin unload $(shell pwd)/$(TARGET)

info:
	@echo "Hyprland pkg-config version: $(HYPRLAND_VERSION)"

VSC_CONF = .vscode/c_cpp_properties.json
vscode:
	cat <<< $$(jq '.configurations[].includePath = ("$(INCLUDES)"|gsub("(^|(?<= ))-I";"")|split(" "))' $(VSC_CONF)) > $(VSC_CONF)

.PHONY: all vscode clean load unload info