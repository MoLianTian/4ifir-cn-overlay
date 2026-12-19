# 4ifir-cn-overlay Makefile
# 需 devkitPro + devkitARM + libtesla
# GitHub Actions: 自动安装 devkitPro + libtesla 后 make

DEVKITPRO    ?= $(shell echo $$DEVKITPRO)
ifeq ($(DEVKITPRO),)
DEVKITPRO    = /opt/devkitpro
endif
DEVKITARM    = $(DEVKITPRO)/devkitARM
include $(DEVKITARM)/libtesla/tesla.pkg

TARGET  := 4ifir-cn-overlay
BUILD   := build
SOURCES := $(wildcard *.cpp)
OBJECTS := $(SOURCES:.cpp=.o)

all: $(BUILD)/$(TARGET).ovl

$(BUILD)/$(TARGET).ovl: $(OBJECTS) | $(BUILD)
	$(CXX) -o $@ $^ $(TESLA_LIBS) $(LDFLAGS) -lnro

%.o: %.cpp
	$(CXX) -c $< -o $@ $(CXXFLAGS) $(TESLA_CFLAGS) -I$(TESLA_INCLUDE)

$(BUILD):
	@mkdir -p $(BUILD)

clean:
	rm -rf $(BUILD) $(OBJECTS)

.PHONY: all clean
