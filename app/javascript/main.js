const Main = () => ({
    
    task: {
        title: '',
        description: '',
        done: false,
        created_at: '',
        show: false,
    },

    init(){
        console.log('Main component initialized');
    },

    selectTask(title, description, done, created_at) {
        this.task.title = title;
        this.task.description = description;
        this.task.done = done == 'true' ? true : false;
        this.task.created_at = created_at;
        this.task.show = true;
        console.log(`Task selected: ${this.task.title}, Done: ${this.task.done}`);
    }

})
window.Main = Main;
window.selectTask = Main().selectTask;
window.task = Main().task;