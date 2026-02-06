#!/bin/bash

echo "Hello from Linux"

name="ATTA"
echo "My name is $name"

echo "First argument: $1"

echo "Second argument: $2"

# If statement

if [ $1 == "start" ]; then
    echo "Starting service..."
elif [ $1 == "stop" ]; then
    echo "Stopping service..."
else
    echo "Invalid argument"
fi

# For Loop
for i in 1 2 3
do 
    echo "Number $i"
done

# while loop
count=10
while [ $count -le 5 ]
do 
    echo "Count is $count"
    count = $((count+1))
done

#function
say_hello() {
    echo "Hello $1"
}

say_hello "Atta"

#User input

echo "Enter your name:"
read name
echo "Hello $name"

#Exit codes
echo $?