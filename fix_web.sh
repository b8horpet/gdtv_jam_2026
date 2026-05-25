#!/bin/bash

mv build/web/pipe_tetris.html build/web/index.html && pushd build/web/ && 7z a ../PipeTetris.zip ./* && rm -rf ./* && mv ../PipeTetris.zip ./ && popd

