#!/bin/bash
ssh -o BatchMode=yes sambha@worker1 "sudo /bin/systemctl suspend"
