
create table Aluno
(
	ra int identity(1,1) not null,
	cpf varchar(11)not null,
	nome varchar(50)not null,

	constraint pk_Aluno primary key (ra),
	constraint uq_cpf unique (cpf)
)

create table Aluno_fone
(
	ra int,
	fone varchar(11)not null,
	tipo varchar (15) not null

	constraint pk_fone primary key (ra,fone),
	constraint fk_fone foreign key(ra) references Aluno(ra)
)

create table Matricula
(
	ra int not null,
	codigo int identity(1,1) not null,
	ano int not null,
	semestre int not null,
	situacao varchar(15) default 'Ativo', --matricula esta ativa ou inativa

	constraint pk_matricula primary key (ra,ano,semestre),
	constraint uq_matricula unique (codigo),
	constraint fk_matricula foreign key (ra) references Aluno(ra)
)

create table Disciplina
(
	sigla char(6) not null,
	nome varchar(25) not null,
	ementa varchar(2000) not null,
	carga_horaria int not null,

	constraint pk_disciplina primary key (sigla)
)

create table Disciplina_matricula
(	
	id int identity(1,1),
	codigo_matricula int not null,
	sigla_disciplina char(6),
	faltas int,
	presenca int,
	situacao varchar(10) default 'Pendente',--aprovado ou reprovado
	nota1 numeric(3,1),
	nota2 numeric(3,1),
	sub numeric(3,1),
	media_final numeric(3,1),

	constraint pk_disciplina_matricula primary key (codigo_matricula,sigla_disciplina),
	constraint uq_id unique (id),
	constraint fk_codigo_matricula foreign key (codigo_matricula) references Matricula(codigo),
	constraint fk_sigla_disciplina foreign key (sigla_disciplina) references Disciplina(sigla)
)

go

create or alter trigger Calcular_media
on Disciplina_matricula
after insert
as
begin
    declare
        @Nota1 numeric(3,1),
        @Nota2 numeric(3,1),
        @Sub numeric(3,1),
        @Media_final numeric(3,1),
        @id int,
        @Situacao varchar(10),
        @Carga_horaria int,
        @Presenca int

    select
        @Nota1 = nota1,
        @Nota2 = nota2,
        @Media_final = media_final,
        @id = id,
        @Sub = sub,
        @Presenca = presenca
    from inserted

    select
        @Carga_horaria = d.carga_horaria
    from Disciplina d
    join inserted i
        on d.sigla = i.sigla_disciplina

    if (@Presenca < (@Carga_horaria * 0.75))
    begin
        update Disciplina_matricula
        set situacao = 'Reprovado'
        where id = @id
    end

    else if (@Nota1 is not null and @Nota2 is not null)
    begin
        set @Media_final = (@Nota1 + @Nota2) / 2

        if (@Media_final < 6 and @Sub is not null)
        begin
            if (@Nota1 <= @Nota2)
                set @Media_final = (@Sub + @Nota2) / 2

            else if (@Nota2 < @Nota1)
                set @Media_final = (@Nota1 + @Sub) / 2
        end

        update Disciplina_matricula
        set media_final = @Media_final
        where id = @id

        if (@Media_final >= 6)
        begin
            update Disciplina_matricula
            set situacao = 'Aprovado'
            where id = @id
        end

        else
        begin
            update Disciplina_matricula
            set situacao = 'Reprovado'
            where id = @id
        end
    end
end

go

INSERT INTO Aluno (cpf, nome)
VALUES
    (12345678910, 'Raul Dalessandro'),
    (10987654321, 'Lázaro Barbosa'),
    (11111111111, 'Daniel Vorcaro');

INSERT INTO Aluno_fone (ra, fone, tipo)
VALUES
    (1, 16999999999, 'celular'),
    (2, 16333333333, 'celular'),
    (3, 16777777777, 'celular');

INSERT INTO Matricula (ra, ano, semestre)
VALUES
    (1, 2026, 1),
    (2, 2026, 1),
    (3, 2026, 2);

INSERT INTO Disciplina (sigla, nome, ementa, carga_horaria)
VALUES
    ('26BD01', 'Banco de dados 1', 'nao sei o que escrever aqui perdao', 100),
    ('26BD02', 'Banco de dados 2', 'nao sei o que escrever aqui perdao', 200),
    ('26SO01', 'Sistemas Opereacionais 1', 'nao sei o que escrever aqui perdao', 100),
    ('26SO02', 'Sistemas Opereacionais 2', 'nao sei o que escrever aqui perdao', 200),
    ('26IN01', 'Ingles 1', 'nao sei o que escrever aqui perdao', 100),
    ('26IN02', 'Ingles 2', 'nao sei o que escrever aqui perdao', 200),
    ('26DS01', 'Desenvolvimento Seguro', 'nao sei o que escrever aqui perdao', 300);



insert into Disciplina_matricula(codigo_matricula,sigla_disciplina,faltas,presenca,nota1,nota2,sub,media_final)
    values(1,'26BD01',0,80,8.5, 3.5,null,null)

insert into Disciplina_matricula(codigo_matricula,sigla_disciplina,faltas,presenca,nota1,nota2,sub,media_final)
    values(1,'26SO01',40,40,2.5, 1.5,5,null)

insert into Disciplina_matricula(codigo_matricula,sigla_disciplina,faltas,presenca,nota1,nota2,sub,media_final)
    values(1,'26IN01',10,90,6.5, 6.5,null,null)

insert into Disciplina_matricula(codigo_matricula,sigla_disciplina,faltas,presenca,nota1,nota2,sub,media_final)
    values(2,'26BD02',40,160,8.5, 3.5,null,null)

insert into Disciplina_matricula(codigo_matricula,sigla_disciplina,faltas,presenca,nota1,nota2,sub,media_final)
    values(2,'26SO02',40,160, 2.5, 1.5,9,null)

insert into Disciplina_matricula(codigo_matricula,sigla_disciplina,faltas,presenca,nota1,nota2,sub,media_final)
    values(2,'26IN02',50,150, 6.5, null,null,null)

insert into Disciplina_matricula(codigo_matricula,sigla_disciplina,faltas,presenca,nota1,nota2,sub,media_final)
    values(3,'26BD01',0,80,8.5, 3,null,null)

insert into Disciplina_matricula(codigo_matricula,sigla_disciplina,faltas,presenca,nota1,nota2,sub,media_final)
    values(3,'26SO02',50,150,8.5, 3.5,null,null)

insert into Disciplina_matricula(codigo_matricula,sigla_disciplina,faltas,presenca,nota1,nota2,sub,media_final)
    values(3,'26DS01',240,60,5, 5,7,null)

select * from Aluno 
select * from Aluno_fone
select * from Matricula
select * from Disciplina_matricula
select * from Disciplina

select  a.ra, 
		a.nome,
		a.cpf,
		m.codigo,
		m.ano,
		m.semestre,
		m.situacao,
		dm.sigla_disciplina,
		d.nome,
		d.carga_horaria,
		dm.faltas,
		dm.presenca,
		dm.nota1,
		dm.nota2,
		dm.sub,
		dm.media_final,
		dm.situacao
	from aluno as a
join Matricula as m on a.ra = m.ra
join Disciplina_matricula as dm on m.codigo = dm.codigo_matricula
join Disciplina as d on dm.sigla_disciplina = d.sigla

drop database Alunos
create database Alunos