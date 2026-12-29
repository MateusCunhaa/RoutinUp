// Define estrutura e atributos de categoria

package model;

public class Categoria {

    // Variaveis (Atributos)
    private String nome;
    private String cor;
    private String icone;
    private int id;
    private int usuarioId;



    // Construtores
    public Categoria(String nome, String cor){
        this.nome = nome;
        this.cor = cor;
    }

    public Categoria (String nome, String cor, String icone){

        this.nome = nome;
        this.cor = cor;
        this.icone = icone;
    }


    public Categoria(){


    }



    //Gets e Sets
    public String getNome(){
        return nome;
    }
    public void setNome(String nome){
        this.nome = nome;
    }


    public String getCor(){
        return cor;
    }
    public void setCor(String cor){
        this.cor = cor;
    }

    public String getIcone() {

        return icone;
    }
    public void setIcone(String icone) {

        this.icone = icone;
    }

    public int getId() {
        return id;
    }
    public void setId(int id) {
        this.id = id;
    }

    public int getUsuarioId(){

        return usuarioId;
    }
    public void setUsuarioId(int usuarioId){

        this.usuarioId = usuarioId;
    }
}

