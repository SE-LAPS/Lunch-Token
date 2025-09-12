# Windows Permissions Fix for Flutter

This guide helps fix the common Windows permissions error that occurs during Flutter development.

## Error Description

```
Flutter failed to delete a directory at "C:\Users\LAHIRU~1\AppData\Local\Temp\flutter_tools.a5370c95\flutter_tools_chrome_device.73081d2e". 
The flutter tool cannot access the file or directory.
Please ensure that the SDK and/or project is installed in a location that has read/write permissions for the current user.
```

## Solutions

### Solution 1: Run as Administrator (Quick Fix)

1. **Close all Flutter/VS Code/Terminal windows**
2. **Run Command Prompt as Administrator:**
   - Press `Windows Key + R`
   - Type `cmd`
   - Press `Ctrl + Shift + Enter` (to run as admin)
   - Click "Yes" when prompted

3. **Navigate to your project:**
   ```cmd
   cd "H:\OSCAR\New folder\token"
   ```

4. **Run Flutter:**
   ```cmd
   flutter run
   ```

### Solution 2: Clear Flutter Temp Files

1. **Close all Flutter processes**

2. **Clear Flutter temp directory:**
   ```cmd
   rd /s /q "%LOCALAPPDATA%\Temp\flutter_tools*"
   ```

3. **Clear Flutter cache:**
   ```cmd
   flutter clean
   flutter pub get
   ```

4. **Try running again:**
   ```cmd
   flutter run
   ```

### Solution 3: Change Project Location

1. **Move your project to a simpler path:**
   - From: `H:\OSCAR\New folder\token`
   - To: `C:\Projects\lunch-token` or `H:\lunch-token`

2. **Avoid paths with:**
   - Spaces (like "New folder")
   - Special characters
   - Very long paths
   - Network drives if possible

### Solution 4: Fix User Permissions

1. **Right-click on Flutter SDK folder**
2. **Select "Properties"**
3. **Go to "Security" tab**
4. **Click "Edit"**
5. **Select your username**
6. **Check "Full Control"**
7. **Click "Apply" and "OK"**

### Solution 5: Disable Antivirus Temporarily

Some antivirus software can interfere with Flutter file operations:

1. **Temporarily disable real-time protection**
2. **Add Flutter SDK and project folders to exclusions**
3. **Try running Flutter again**

### Solution 6: Use Different Browser

If using Chrome web target:

1. **Try running on Edge:**
   ```cmd
   flutter run -d edge
   ```

2. **Or try Windows desktop:**
   ```cmd
   flutter run -d windows
   ```

## Prevention Tips

### 1. Use Proper Project Structure
```
C:\Projects\
├── lunch-token\          # No spaces, short path
├── other-flutter-apps\
└── ...
```

### 2. Run PowerShell as Administrator
Always run development tools with elevated permissions on Windows.

### 3. Exclude Flutter from Antivirus
Add these folders to your antivirus exclusions:
- Flutter SDK directory
- Your projects directory
- `%LOCALAPPDATA%\Temp\flutter_tools*`

### 4. Use Windows Subsystem for Linux (WSL)
Consider using WSL2 for Flutter development to avoid Windows-specific permission issues.

## Verification

After applying any solution:

1. **Clean and get dependencies:**
   ```cmd
   flutter clean
   flutter pub get
   ```

2. **Check Flutter doctor:**
   ```cmd
   flutter doctor -v
   ```

3. **Run the app:**
   ```cmd
   flutter run
   ```

## Additional Notes

- The error is usually harmless and doesn't affect app functionality
- It's related to Windows file locking mechanisms
- Flutter is trying to clean up temporary files but Windows prevents deletion
- The app should still run normally despite this warning

## If Nothing Works

1. **Restart your computer**
2. **Ensure no other Flutter processes are running**
3. **Try the solutions again in order**
4. **Consider reinstalling Flutter SDK in a different location**

## Alternative: Use Flutter on WSL2

For the best development experience on Windows:

1. **Install WSL2**
2. **Install Flutter in WSL2**
3. **Develop your Flutter apps in the Linux environment**

This eliminates most Windows-specific file permission issues. 