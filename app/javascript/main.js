const Main = () => ({
    
    tasks: [],
    task_id: 0,
    tags: [],
    
    showTaskForm: false,
    newTaskTitle: '',

    showTagModal: false,
    filteredTags: [],
    allTags: [],
    tag_form: {
        search: '',
    },

    //x-model
    form: {
        title: '',
        description: '',
        done: null,
    },

    showDeleteModal: false,
    profileMenuOpen: false,

    ConfigurationModal: {
        show: false,
        option: 1,
    },
    users: [],

    user_form: {
        id: 0,
        first_name: '',
        last_name: '',
        email: '',
        city: '',
        bio: '',
        password: '',
        password_confirmation: '',
    },


    async init(){
        await this.fetchTasks();
    },

    async fetchTags(){
        const response = await fetch('/tags.json');
        if (!response.ok) {
            console.error('Failed to fetch tags:', response.statusText);
            return;
        }
        this.allTags = await response.json();
        this.filteredTags = JSON.parse(JSON.stringify(this.allTags)) // Inicialmente, exibe todas as tags
    },

    async fetchTasks() {
        const response = await fetch('/tasks.json');
        if (!response.ok) {
            console.error('Failed to fetch tasks:', response.statusText);
            return;
        }
        this.tasks = await response.json();
    },

    async addTask(){
        if (!this.newTaskTitle.trim()) {
            console.warn('Task title cannot be empty');
            return;
        }

        const response = await fetch('/tasks.json', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': this.getCSRFToken()
            },
            body: JSON.stringify({ title: this.newTaskTitle, description: '', done: false })
        });

        if (!response.ok) {
            console.error('Failed to add task:', response.statusText);
            return;
        }

        const newTask = await response.json();
        this.tasks.push(newTask);
        this.newTaskTitle = ''; // Limpa o campo de entrada
    },

    async updateTask(field){
        const taskId = this.task_id;
        if (!taskId) {
            console.error('No task selected for update');
            return;
        }

        const updatedData = {
            [field]: this.form[field]
        };

        const response = await fetch(`/tasks/${taskId}.json`, {
            method: 'PATCH',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': this.getCSRFToken()
            },
            body: JSON.stringify(updatedData)
        })
        if (!response.ok) {
            console.error(`Failed to update task ${taskId}:`, response.statusText);
            return;
        }
        const updatedTask = await response.json();
        this.__selectTask(updatedTask);
        this.tasks = this.tasks.map(task =>
            task.id === updatedTask.id ? updatedTask : task
        );
    },

    async deleteTask() {
        if (!this.task_id) {
            console.error('No task selected for deletion');
            return;
        }
        const response = await fetch(`/tasks/${this.task_id}.json`, {
            method: 'DELETE',
            headers: {
                'X-CSRF-Token': this.getCSRFToken()
            }
        });
        if (!response.ok) {
            console.error(`Failed to delete task ${this.task_id}:`, response.statusText);
            return;
        }
        this.tasks = this.tasks.filter(task => task.id !== this.task_id);
        this.task_id = 0;               // Reseta o ID da tarefa selecionada
        this.showDeleteModal = false;   // Fecha o modal de exclusão
        this.showTaskForm = false;      // Fecha o formulário de tarefa

        alert('Task deleted successfully!');
    },
    
    async removeTagFromTask(tag_id) {
        const tagIndex = this.tags.findIndex(t => t.id === tag_id);
        if (tagIndex === -1) return; // Tag not found in the task

        this.tags.splice(tagIndex, 1); // Remove the tag from the local array

        if (!this.task_id) {
            console.error('No task selected to remove tag');
            return;
        }

        const updatedIds = this.tags.map(t => t.id);
        fetch(`/tasks/${this.task_id}.json`, {
            method: 'PATCH',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': this.getCSRFToken()
            },
            body: JSON.stringify({ task: { tag_ids: updatedIds } })
        }).then(res => {
            if (!res.ok) {
                console.error('Failed to update task tags:', res.statusText);
                return;
            }
            return res.json();
        });

    },

    async deleteTag(tag_id) {
        const tag = this.allTags.find(t => t.id === tag_id);
        if (!tag) {
            console.error('Tag not found for deletion');
            return;
        }
        const tag_task_index = this.tags.findIndex(t => t.id === tag_id);
        if (tag_task_index !== -1) await this.removeTagFromTask(tag_id); // Remove tag from the current task
        
        this.tasks.forEach(task => {
            const taskTagIndex = task.tags.findIndex(t => t.id === tag_id);
            if (taskTagIndex !== -1) {
                task.tags.splice(taskTagIndex, 1); // Remove tag from all tasks
            }
        });

        // Now delete the tag from the server
        const response = await fetch(`/tags/${tag_id}.json`, {
            method: 'DELETE',
            headers: {
                'X-CSRF-Token': this.getCSRFToken()
            }
        });
        if (!response.ok) {
            console.error(`Failed to delete tag ${tag_id}:`, response.statusText);
            return;
        }
        this.allTags = this.allTags.filter(t => t.id !== tag_id); // Remove tag from the list of all tags
        this.filteredTags = this.filteredTags.filter(t => t.id !== tag_id); // Remove tag from the filtered list
        alert('Tag deleted successfully!');
    },

    async fetchUser() {
        const res = await fetch("/users/me.json");
        if (res.ok) {
            const data = await res.json();
            this.user_form.id = data.id;
            this.user_form.first_name = data.first_name;
            this.user_form.last_name = data.last_name;
            this.user_form.email = data.email;
            this.user_form.city = data.city;
            this.user_form.bio = data.profile.bio;
        }
    },

    async fetchUsers() {
        const res = await fetch("/users/adm-list.json");
        if (res.ok) {
            const data = await res.json();
            this.users = data.map(user => ({
                id: user.id,
                first_name: user.first_name,
                last_name: user.last_name,
                email: user.email
            }));
            console.log('Users fetched successfully:', this.users);
        } else {
            console.error('Failed to fetch users:', res.statusText);
        }
    },
    
    async updateProfile(){
        if (!this.user_form.first_name.trim() || !this.user_form.last_name.trim()) {
            console.warn('First name and last name cannot be empty');
            return;
        }

        const response = await fetch(`/users/${this.user_form.id}.json`, {
            method: 'PATCH',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': this.getCSRFToken()
            },
            body: JSON.stringify({
                user: {
                    first_name: this.user_form.first_name,
                    last_name: this.user_form.last_name,
                    email: this.user_form.email,
                    city: this.user_form.city,
                    profile_attributes: {
                        bio: this.user_form.bio
                    },
                    password: this.user_form.password,
                    password_confirmation: this.user_form.password_confirmation,
                }
            })
        });

        if (!response.ok) {
            console.error('Failed to update profile:', response.statusText);
            return;
        }
        alert('Profile updated successfully!');
    },

    async deleteUser(user_id) {
        if (!user_id) {
            console.error('No user selected for deletion');
            return;
        }
        const response = await fetch(`/users/${user_id}.json`, {
            method: 'DELETE',
            headers: {
                'X-CSRF-Token': this.getCSRFToken()
            }
        });
        if (!response.ok) {
            console.error(`Failed to delete user ${user_id}:`, response.statusText);
            return;
        }
        this.users = this.users.filter(user => user.id !== user_id);
        alert('User deleted successfully!');
    },

    async deleteAccount() {
        const response = await fetch('/users/delete_me.json', {
            method: 'DELETE',
            headers: {
                'X-CSRF-Token': this.getCSRFToken()
            }
        });
        if (!response.ok) {
            console.error('Failed to delete account:', response.statusText);
            return;
        }
        // Optionally, redirect or show a success message
        window.location.href = '/'; // Redirect to home page after deletion
        alert('Account deleted successfully!'); 
    },

    openProfileMenu(){
        this.profileMenuOpen = !this.profileMenuOpen;
    },

    openDeleteTaskModal(taks_index){
        const task = this.tasks[taks_index];
        if (!task) {
            console.error('Task not found for deletion');
            return;
        }
        this.task_id = task.id;
        this.showDeleteModal = true;
    },

    getCSRFToken() {
        return document.querySelector('meta[name="csrf-token"]').getAttribute('content');
    },

    __selectTask(task){
        this.$refs.task_title.value = task.title;
        this.$refs.task_description.value = task.description;
        this.$refs.task_created_at.innerText = this.formatDate(task.created_at);
        this.$refs.task_done.checked = task.done;
        this.tags = task.tags || [];
    },

    selectTask(index) {
        const selected = this.tasks[index];
        if (!selected) return;
        this.task_id = selected.id;
        // Atualize os campos manualmente sem trocar a referência
        this.__selectTask(selected);
        this.showTaskForm = true;
    },

    addTagToTask(tag) {
        const tagIndex = this.tags.findIndex(t => t.id === tag.id);
        if (tagIndex !== -1) return;
        this.tags.push(tag);

        if (!this.task_id) {
            console.error('No task selected to add tag');
            return;
        }
        
        const updatedIds = this.tags.map(t => t.id);
        const response = fetch(`/tasks/${this.task_id}.json`, {
            method: 'PATCH',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': this.getCSRFToken()
            },
            body: JSON.stringify({ task: { tag_ids: updatedIds } })
        }).then(res => {
            if (!res.ok) {
                console.error('Failed to update task tags:', res.statusText);
                return;
            }
            return res.json();
        })
    },

    async createAndAddTag(){
        const response = await fetch('/tags.json', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': this.getCSRFToken()
            },
            body: JSON.stringify({ name: this.tag_form.search })
        });
        if (!response.ok) {
            console.error('Failed to create tag:', response.statusText);
            return;
        }
        const newTag = await response.json();
        this.tag_form.search = ''; // Limpa o campo de entrada
        this.showTagModal = false; // Fecha o modal após criar a tag
        this.addTagToTask(newTag); // Adiciona a nova tag à tarefa atual
    },


    filterTags(){
        const search = this.tag_form.search.toLowerCase();
        this.filteredTags = this.allTags.filter(tag => 
            tag.name.toLowerCase().includes(search)
        );
    },

    formatDate(dateString) {
        const date = new Date(dateString);
        return date.toLocaleDateString('pt-BR', {
            year: 'numeric',
            month: '2-digit',
            day: '2-digit',
            hour: '2-digit',
            minute: '2-digit'
        });
    },

    async openConfigurationMenu(option = 1) {
        this.ConfigurationModal.show = true;
        this.ConfigurationModal.option = option;
        if (option === 1) await this.fetchUser();
        else if (option === 2) await this.fetchUsers();  
    }

})
window.Main = Main;
window.selectTask = Main().selectTask;