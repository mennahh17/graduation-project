import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grad_project/features/account/presentation/screens/followers_screen.dart';
import 'package:grad_project/features/account/presentation/screens/friends_screen.dart';
import 'package:grad_project/features/home/presentation/widgets/custom_app_drawer.dart';
import 'package:grad_project/features/notifications/presentation/screens/notifications_screen.dart';

enum AccountTab { posts, plants }

class AccountScreen extends StatefulWidget {
  final String userName;

  const AccountScreen({
    super.key,
    required this.userName,
  });

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  AccountTab selectedTab = AccountTab.posts;

  int followersCount = 0;
  int friendsCount = 0;

  String displayName = '';
  String? profileImagePath;

  final List<PlantItem> plants = [];
  final List<UserPost> posts = [];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      final savedFullName = prefs.getString('profile_full_name');
      final savedUsername = prefs.getString('profile_username');

      displayName =
          (savedUsername != null && savedUsername.trim().isNotEmpty)
              ? savedUsername.trim()
              : (savedFullName != null && savedFullName.trim().isNotEmpty)
                  ? savedFullName.trim()
                  : widget.userName;

      profileImagePath = prefs.getString('profile_image_path');
    });
  }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  void _switchTab(AccountTab tab) {
    setState(() {
      selectedTab = tab;
    });
  }

  Future<void> _openAddPostScreen() async {
    final UserPost? newPost = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPostScreen(userName: displayName),
      ),
    );

    if (newPost != null) {
      setState(() {
        posts.insert(0, newPost);
        selectedTab = AccountTab.posts;
      });
    }
  }

  Future<void> _openAddPlantScreen() async {
    final PlantItem? newPlant = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddPlantNoteScreen(),
      ),
    );

    if (newPlant != null) {
      setState(() {
        plants.insert(0, newPlant);
        selectedTab = AccountTab.plants;
      });
    }
  }

  void _toggleLike(int index) {
    setState(() {
      posts[index].isLiked = !posts[index].isLiked;
      if (posts[index].isLiked) {
        posts[index].likesCount++;
      } else {
        if (posts[index].likesCount > 0) {
          posts[index].likesCount--;
        }
      }
    });
  }

  void _openCommentsSheet(int index) {
    final TextEditingController commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF5EEDB),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: SizedBox(
                      width: 50,
                      child: Divider(
                        thickness: 4,
                        color: Color(0xFFB9B09F),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Comments',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6F8F2C),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (posts[index].comments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 14),
                      child: Text(
                        'No comments yet.',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF8F8677),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: 220,
                      child: ListView.separated(
                        itemCount: posts[index].comments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, commentIndex) {
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              posts[index].comments[commentIndex],
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF4A4A4A),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: commentController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Write a comment...',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        final text = commentController.text.trim();
                        if (text.isEmpty) return;

                        setState(() {
                          posts[index].comments.add(text);
                        });

                        setModalState(() {});
                        commentController.clear();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF97B647),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Add Comment',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      commentController.dispose();
    });
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Builder(
              builder: (context) {
                return IconButton(
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  icon: const Icon(
                    Icons.menu,
                    color: Colors.white,
                    size: 30,
                  ),
                );
              },
            ),
            IconButton(
              onPressed: _openNotifications,
              icon: const Icon(
                Icons.notifications_none,
                color: Colors.white,
                size: 28,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '@$displayName',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: const Color(0xFFF5EEDB),
              backgroundImage: profileImagePath != null &&
                      profileImagePath!.trim().isNotEmpty
                  ? FileImage(File(profileImagePath!))
                  : null,
              child: profileImagePath == null || profileImagePath!.trim().isEmpty
                  ? const Icon(
                      Icons.person,
                      size: 36,
                      color: Color(0xFF97B647),
                    )
                  : null,
            ),
            const SizedBox(width: 22),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StatItem(
                    title: 'Posts',
                    value: posts.length.toString(),
                  ),
                  _StatItem(
                    title: 'Followers',
                    value: followersCount.toString(),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FollowersScreen(),
                        ),
                      );
                    },
                  ),
                  _StatItem(
                    title: 'Friends',
                    value: friendsCount.toString(),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FriendsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _TabButton(
              title: 'Posts',
              isSelected: selectedTab == AccountTab.posts,
              onTap: () => _switchTab(AccountTab.posts),
            ),
            _TabButton(
              title: 'Plants',
              isSelected: selectedTab == AccountTab.plants,
              onTap: () => _switchTab(AccountTab.plants),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildPostsView() {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: SizedBox(
            width: 130,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _openAddPostScreen,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF5EEDB),
                foregroundColor: const Color(0xFF97B647),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text(
                'Add Post',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (posts.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            decoration: BoxDecoration(
              color: const Color(0xFF8FAE42),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white70),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.post_add_outlined,
                  size: 60,
                  color: Colors.white,
                ),
                const SizedBox(height: 14),
                const Text(
                  'No posts yet',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Press Add Post to create your first post.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: 140,
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: _openAddPostScreen,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF5EEDB),
                      foregroundColor: const Color(0xFF97B647),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text(
                      'Add Post',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: List.generate(
              posts.length,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: _PostCard(
                  post: posts[index],
                  onLikeTap: () => _toggleLike(index),
                  onCommentTap: () => _openCommentsSheet(index),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPlantsView() {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: _openAddPlantScreen,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFF5EEDB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.add,
                color: Color(0xFF97B647),
                size: 24,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (plants.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            decoration: BoxDecoration(
              color: const Color(0xFF8FAE42),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white70),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.local_florist_outlined,
                  size: 60,
                  color: Colors.white,
                ),
                SizedBox(height: 14),
                Text(
                  'No plants yet',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Press + to add your first plant.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            itemCount: plants.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 18,
              mainAxisSpacing: 18,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, index) {
              final plant = plants[index];

              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF8FAE42),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white70),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    plant.imagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              File(plant.imagePath!),
                              height: 70,
                              width: 70,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Container(
                            height: 70,
                            width: 70,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5EEDB),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.local_florist,
                              size: 34,
                              color: Color(0xFF97B647),
                            ),
                          ),
                    const SizedBox(height: 12),
                    Text(
                      plant.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF97B647),
      drawer: CustomAppDrawer(
        userName: displayName.isEmpty ? widget.userName : displayName,
        currentRoute: 'account',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              if (selectedTab == AccountTab.posts)
                _buildPostsView()
              else
                _buildPlantsView(),
            ],
          ),
        ),
      ),
    );
  }
}

class AddPostScreen extends StatefulWidget {
  final String userName;

  const AddPostScreen({
    super.key,
    required this.userName,
  });

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final TextEditingController noteController = TextEditingController();
  final ImagePicker picker = ImagePicker();

  String? selectedImagePath;

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        selectedImagePath = pickedFile.path;
      });
    }
  }

  void _savePost() {
    final note = noteController.text.trim();

    if (note.isEmpty && selectedImagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add note or image'),
        ),
      );
      return;
    }

    final post = UserPost(
      userName: widget.userName,
      text: note.isEmpty ? 'New post' : note,
      imagePath: selectedImagePath,
      plantName: '',
      likesCount: 0,
      comments: [],
      isLiked: false,
    );

    Navigator.pop(context, post);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Color(0xFF97B647),
                    ),
                  ),
                  IconButton(
                    onPressed: _openNotifications,
                    icon: const Icon(
                      Icons.notifications_none,
                      color: Color(0xFF97B647),
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Create new post',
                style: TextStyle(
                  color: Color(0xFF97B647),
                  fontSize: 27,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF97B647),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 260,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5EEDB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFF8D5F2C),
                          width: 1.2,
                        ),
                      ),
                      child: selectedImagePath == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 70,
                                  color: Color(0xFF97B647),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Upload photo',
                                  style: TextStyle(
                                    color: Color(0xFF97B647),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: _pickImage,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF97B647),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text(
                                    'Upload file',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.file(
                                File(selectedImagePath!),
                                width: double.infinity,
                                height: 260,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: noteController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Write your note...',
                        filled: true,
                        fillColor: const Color(0xFFF5EEDB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Center(
                child: SizedBox(
                  width: 130,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _savePost,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF97B647),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddPlantNoteScreen extends StatefulWidget {
  const AddPlantNoteScreen({super.key});

  @override
  State<AddPlantNoteScreen> createState() => _AddPlantNoteScreenState();
}

class _AddPlantNoteScreenState extends State<AddPlantNoteScreen> {
  final TextEditingController noteController = TextEditingController();
  final ImagePicker picker = ImagePicker();

  String? selectedImagePath;

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        selectedImagePath = pickedFile.path;
      });
    }
  }

  void _savePlant() {
    final note = noteController.text.trim();

    if (note.isEmpty && selectedImagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add photo or note'),
        ),
      );
      return;
    }

    String plantName;
    if (note.isNotEmpty) {
      final words = note.split(' ');
      plantName = words.take(2).join(' ');
      if (plantName.length > 18) {
        plantName = '${plantName.substring(0, 18)}...';
      }
    } else {
      plantName = 'New Plant';
    }

    final plant = PlantItem(
      name: plantName,
      note: note,
      imagePath: selectedImagePath,
    );

    Navigator.pop(context, plant);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Color(0xFF97B647),
                    ),
                  ),
                  IconButton(
                    onPressed: _openNotifications,
                    icon: const Icon(
                      Icons.notifications_none,
                      color: Color(0xFF97B647),
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Add Photo and note here',
                style: TextStyle(
                  color: Color(0xFF97B647),
                  fontSize: 27,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF97B647),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 260,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5EEDB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFF8D5F2C),
                          width: 1.2,
                        ),
                      ),
                      child: selectedImagePath == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 70,
                                  color: Color(0xFF97B647),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Upload photo',
                                  style: TextStyle(
                                    color: Color(0xFF97B647),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: _pickImage,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF97B647),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text(
                                    'Upload file',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'only jpeg , png allowed',
                                  style: TextStyle(
                                    color: Color(0xFF8D5F2C),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.file(
                                File(selectedImagePath!),
                                width: double.infinity,
                                height: 260,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: noteController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Write your note...',
                        filled: true,
                        fillColor: const Color(0xFFF5EEDB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Center(
                child: SizedBox(
                  width: 130,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _savePlant,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF97B647),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final UserPost post;
  final VoidCallback onLikeTap;
  final VoidCallback onCommentTap;

  const _PostCard({
    required this.post,
    required this.onLikeTap,
    required this.onCommentTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF8FAE42),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white70),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xFFF5EEDB),
                  child: Icon(
                    Icons.person,
                    color: Color(0xFF97B647),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    post.userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            height: 1,
            color: Colors.white54,
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.plantName.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      post.plantName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                Text(
                  post.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    height: 1.5,
                  ),
                ),
                if (post.imagePath != null) ...[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      File(post.imagePath!),
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            width: double.infinity,
            height: 1,
            color: Colors.white54,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onLikeTap,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7F9D39),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            post.isLiked
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'React (${post.likesCount})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: onCommentTap,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7F9D39),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.mode_comment_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Comment (${post.comments.length})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback? onTap;

  const _StatItem({
    required this.title,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 118,
      height: 42,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isSelected ? const Color(0xFFF5EEDB) : Colors.transparent,
          foregroundColor:
              isSelected ? const Color(0xFF97B647) : Colors.white,
          elevation: 0,
          side: isSelected
              ? BorderSide.none
              : const BorderSide(color: Colors.white54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: isSelected ? const Color(0xFF97B647) : Colors.white,
          ),
        ),
      ),
    );
  }
}

class PlantItem {
  final String name;
  final String note;
  final String? imagePath;

  PlantItem({
    required this.name,
    required this.note,
    required this.imagePath,
  });
}

class UserPost {
  final String userName;
  final String text;
  final String? imagePath;
  final String plantName;
  int likesCount;
  bool isLiked;
  final List<String> comments;

  UserPost({
    required this.userName,
    required this.text,
    required this.imagePath,
    required this.plantName,
    required this.likesCount,
    required this.comments,
    required this.isLiked,
  });
}