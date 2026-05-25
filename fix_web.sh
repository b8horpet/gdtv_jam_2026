#!/bin/bash

mv build/web/pipe_tetris.html build/web/index.html && pushd build/web/ && 7z a ../PipeTetris_web.zip ./* && rm -rf ./* && mv ../PipeTetris_web.zip ./ && popd

