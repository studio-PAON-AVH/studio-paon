<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:sp="http://www.utc.fr/ics/scenari/v3/primitive"
								xmlns:sc="http://www.utc.fr/ics/scenari/v3/core"
								xmlns:xalan="http://xml.apache.org/xalan"
								xmlns:java="http://xml.apache.org/xslt/java"
								xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
								xmlns:redirect="com.scenari.xsldom.xalan.lib.Redirect"
								xmlns:dtb="http://www.daisy.org/z3986/2005/dtbook/"
								xmlns:paon="editadapt.fr:paon"
                                xmlns:pa="http://avh.asso.fr/paon/alternatives"
								xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
								version="1.0"
								extension-element-prefixes="redirect" exclude-result-prefixes="xalan java sc sp" xsi:schemaLocation="editadapt.fr:paon ">

	<xsl:output method="xml" version="1.0" encoding="UTF-8" indent="yes"/>
	<xsl:param name="vDialog"/>
	<xsl:param name="vAgent"/>

	<xsl:variable name="notFlow" select="'level1 level2 level3 level4 level5 level6 h1 h2 h3 h4 h5 h6 note bridgehead'"/>

	<xsl:variable name="externalblock" select="' '" />
	<xsl:variable name="externalinline" select="' '" />
	<xsl:variable name="externalFlow" select="' '" />
	<xsl:variable name="externalNamespaces" select="' '" />


	<!-- ########### Entité du dtbook 2005-3 ############ -->

	<xsl:variable name="dtbookblocknoimggroup" select="' author prodnote sidebar note annotation '"/>
	<xsl:variable name="inlineinblock" select="' a cite samp kbd pagenum '" />
	<!-- inlines that may alternatively be in block elements. -->
	<xsl:variable name="block" select="concat($dtbookblocknoimggroup,  $externalFlow, ' p list dl div blockquote img imggroup poem linegroup byline dateline epigraph table address line ')" />
	<!-- block elements from [HTML401STRICT] dtd augmented by dtbook-unique
			 elements (note: list container difers from html ol and ul.) -->
	<xsl:variable name="blocknoimggroup" select="concat($dtbookblocknoimggroup, ' p list dl div blockquote poem linegroup byline dateline epigraph table address line ')" />
	<!-- block elements from [HTML401STRICT] dtd augmented by dtbook-unique
			elements. -->
	<xsl:variable name="docblockorinline" select="concat($inlineinblock, $block, ' doctitle docauthor covertitle bridgehead ')" />
	<!-- common non-head elements for use with level or levelN -->

	<!--============================= Text Markup =============================-->

	<!-- inline text elements -->
	<xsl:variable name="phrase" select="' em strong dfn code samp kbd cite abbr acronym '" />

	<!-- special inline text elements -->
	<xsl:variable name="special" select="' a img imggroup br q sub sup span bdo '" />

	<!-- specialnoa inline text elements for anchor <a> -->
	<xsl:variable name="specialnoa" select="' img imggroup br q sub sup span bdo '" />


	<!--=========================== Inline Entities ===========================-->

	<!-- dtbook added inline text elements -->
	<xsl:variable name="dtbookinline" select="concat( $externalFlow, $externalinline, ' sent w pagenum prodnote annoref noteref ')" />

	<!-- inline text elements -->
	<xsl:variable name="inline" select="concat($phrase, $special, $dtbookinline, ' #PCDATA ')" />

	<!-- inlinenoa excludes nested <a> -->
	<xsl:variable name="inlinenoa" select="concat($phrase, $specialnoa, $dtbookinline, ' #PCDATA ')" />

	<!-- inlines excludes direct nesting of sentences <sent> -->
	<xsl:variable name="inlines" select="concat( $externalFlow, $externalinline, $phrase, $special, ' #PCDATA pagenum w prodnote annoref noteref ')" />

	<!-- inlinew for word <w> excludes any of the %dtbookinline; -->
	<xsl:variable name="inlinew" select="concat( $externalFlow, $externalinline, $phrase, $special, ' #PCDATA ')" />

	<!-- inlinenopagenum excludes direct <pagenum> in <table> <th> and <td>. -->
	<xsl:variable name="inlinenopagenum" select="concat($externalinline, $phrase, $special, ' #PCDATA sent w annoref noteref ')" />

	<!-- inlinenoprodnote excludes direct <prodnote>, as they shouldn't nest -->
	<xsl:variable name="inlinenoprodnote" select="concat($externalinline, $phrase, $special, ' #PCDATA sent w pagenum annoref noteref ')" />

	<!--=================== Flow (Block or Inline) Entities ===================-->

	<!-- flow elements add inlinenoprodnote to block -->
	<xsl:variable name="flow" select="concat( $externalFlow, $inlinenoprodnote, $blocknoimggroup)" />

	<!-- flownopagenum ideally excludes pagenum though can get in
			indirectly through elements of %blocknoimggroup; -->
	<xsl:variable name="flownopagenum" select="concat( $externalFlow, $inlinenopagenum, $blocknoimggroup)" />

	<!-- ########### FIN Entité du dtbook 2005-3 ############ -->

	<!-- NP 2026/12/02 : notFlow n'est pas assez précis (si j'ai bien compris l'usage dans la xsl) :
		 - les éléments tels que les h1..h6 et les notes doivent être ignorés dans le traitement en mode flow
		 - Les levels et les bridgehead sont censé créer des blocks spéciaux suivis de block de contenus
		 Pour le moment je crée juste une variable "contentSplitter" (notFlow sans les notes) pour indiquer
		 ce qui peut "couper en 2" le mode flow et régler le problème de doublons sur les notes
		 -->
	<xsl:variable name="contentSplitter" select="'level1 level2 level3 level4 level5 level6 h1 h2 h3 h4 h5 h6 bridgehead'"/>

	<!-- Structure principale de l'item -->
	<xsl:template match="dtb:dtbook">
		<sc:item>
			<paon:book>
				<!-- méta données -->
				<paon:bookM>
					<sp:title>
						<xsl:apply-templates select="dtb:book/dtb:frontmatter/dtb:doctitle" mode="meta"/>
					</sp:title>
					<sp:author>
						<xsl:apply-templates select="dtb:book/dtb:frontmatter/dtb:docauthor" mode="meta"/>
					</sp:author>
					<!-- Appel pour publier chaque balise meta inconnue dans un commentaire autonome -->
					<xsl:apply-templates select="dtb:head/*"/>
				</paon:bookM>
				<sp:frontmatter>
					<paon:frontmatterM>
						<sp:publisher>
							<xsl:choose>
								<xsl:when test="dtb:head/dtb:meta[@name='dtb:sourcePublisher']/@content">
									<xsl:value-of select="dtb:head/dtb:meta[@name='dtb:sourcePublisher']/@content"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:value-of select="dtb:head/dtb:meta[@name='dc:Publisher']/@content"/>
								</xsl:otherwise>
							</xsl:choose>
						</sp:publisher>
						<sp:legalsException>Cette adaptation est réalisée et diffusée dans le cadre de l’exception au droit d’auteur en faveur des personnes en situation de handicap prévue aux articles L. 122-5, L. 122-5-1 et L. 122-5-2 et R. 122-13 à 22 du code de la propriété intellectuelle. Cette adaptation ne peut être utilisée que par la personne qui l’a empruntée et ne doit en aucune manière être transmise à un tiers de quelque façon que ce soit.</sp:legalsException>
					</paon:frontmatterM>
				</sp:frontmatter>
				<sp:backcover>
					<paon:backcoverM>
						<sp:backResume>
							<paon:text>
								<xsl:value-of select="java:get(java:getVar($vDialog, 'persistMetas'), 'resumeElectre')" disable-output-escaping="yes"/>
							</paon:text>
						</sp:backResume>
					</paon:backcoverM>
				</sp:backcover>
				<xsl:apply-templates select="dtb:book/dtb:frontmatter/*"/>
				<xsl:apply-templates select="dtb:book/dtb:bodymatter/*"/>
				<xsl:apply-templates select="dtb:book/dtb:rearmatter/*"/>
				<sp:backmatter>
					<paon:backmatterM>
						<!-- transfert de la date de parution du tableau -->
						<xsl:variable name="dateParution" select="java:get(java:getVar($vDialog, 'persistMetas'), 'dateParution')" />
						<xsl:if test="$dateParution">
							<xsl:variable name="anneeParution" select="substring-before($dateParution,'-')" />
							<xsl:variable name="moisParution" select="substring-after($dateParution,'-')" />
							<xsl:choose>
								<xsl:when test="$anneeParution">
									<sp:publishingYear>
										<xsl:comment>année importée depuis le tableau</xsl:comment>
										<xsl:value-of select="$anneeParution"/>
									</sp:publishingYear>
								</xsl:when>
								<xsl:otherwise> <!-- (une date de parution trouvé mais pas de tiret : date de parution sans mois-->
									<sp:publishingYear>
										<xsl:comment>année importée depuis le tableau</xsl:comment>
										<xsl:value-of select="$dateParution"/>
									</sp:publishingYear>
								</xsl:otherwise>
							</xsl:choose>
							<xsl:if test="$moisParution">
								<sp:publishingMonth>
									<xsl:comment>mois importé depuis le tableau</xsl:comment>
									<xsl:value-of select="$moisParution"/>
								</sp:publishingMonth>
							</xsl:if>
						</xsl:if>
						<sp:isbn>
							<xsl:comment>isbn importé depuis le tableau de bord</xsl:comment>
							<xsl:value-of select="java:get(java:getVar($vDialog, 'persistMetas'), 'isbn')"/>
						</sp:isbn>
						<xsl:for-each select="dtb:head/dtb:meta[@name='dtb:source']">
							<sp:secondaryIsbn>
								<xsl:comment>isbn importé depuis le fichier importé</xsl:comment>
								<xsl:value-of select="@content"/>
							</sp:secondaryIsbn>
						</xsl:for-each>
						<xsl:if test="dtb:head/dtb:meta[@name='dtb:rights' or @name='dc:rights' or @name='dc:Rights' or name='dc:description' or name='dc:Description']">
							<sp:others>
								<paon:text>
									<xsl:for-each select="dtb:head/dtb:meta[@name='dtb:rights' or @name='dc:rights' or @name='dc:Rights']">
										<sc:para xml:space="preserve"><xsl:value-of select="@content"/></sc:para>
									</xsl:for-each>
									<xsl:for-each select="dtb:head/dtb:meta[@name='dc:description' or @name='dc:Description']">
										<sc:para xml:space="preserve"><xsl:value-of select="@content"/></sc:para>
									</xsl:for-each>
								</paon:text>
							</sp:others>
						</xsl:if>
					</paon:backmatterM>
				</sp:backmatter>
			</paon:book>
		</sc:item>
	</xsl:template>

	<!-- Traitement spécifique des métas -->
	<xsl:template match="dtb:doctitle" mode="meta">
		<xsl:apply-templates select="node()" mode="meta"/>
	</xsl:template>
	<xsl:template match="dtb:docauthor" mode="meta">
		<xsl:apply-templates select="node()" mode="meta"/>
	</xsl:template>
	<xsl:template match="text()" mode="meta">
		<xsl:copy/>
	</xsl:template>
	<xsl:template match="dtb:br" mode="meta">
		<xsl:text> </xsl:text>
	</xsl:template>

	<!-- supp d'éléments traités dans le tag racine -->
	<xsl:template match="dtb:doctitle"/>
	<xsl:template match="dtb:docauthor"/>
	<xsl:template match="dtb:meta[@name='dc:Publisher']"/>
	<xsl:template match="dtb:meta[@name='dc:description']"/>
	<xsl:template match="dtb:meta[@name='dtb:rights' or @name='dc:Rights']"/>
	<xsl:template match="dtb:meta[@name='dtb:source']"/>
	<!-- Récupéré dans le frontmatter -->
	<xsl:template match="dtb:meta[@name='dc:Title']"/>
	<xsl:template match="dtb:meta[@name='dc:Creator']"/>

	<!-- Infos volonrairement supprimmées -->
	<xsl:template match="dtb:meta[@name='dc:Identifier']"/>
	<xsl:template match="dtb:meta[@name='dc:Date']"/>
	<xsl:template match="dtb:meta[@name='dc:Language']"/>
	<xsl:template match="dtb:meta[@name='dt:version']"/>
	<xsl:template match="dtb:meta[@name='dtb:uid']"/>
	<xsl:template match="dtb:meta[@name='dtb:producer']"/>


	<!-- Éléments de structure -->
	<xsl:template match="dtb:level1">
		<xsl:choose>
			<xsl:when test="@class='dedicace'">
				<sp:inscription>
					<paon:inscriptionM/>
					<xsl:if test="dtb:*[not(contains($notFlow, local-name()))]">
						<paon:flow>
							<xsl:apply-templates select="*[1]" mode="flow"/>
						</paon:flow>
					</xsl:if>
				</sp:inscription>
			</xsl:when>
			<xsl:when test="@class='collection'">
				<sp:sameAuthor>
					<paon:sameAuthorM/>
					<xsl:if test="dtb:*[not(contains($notFlow, local-name()))]">
						<paon:flow>
							<xsl:apply-templates select="*[1]" mode="flow"/>
						</paon:flow>
					</xsl:if>
				</sp:sameAuthor>
			</xsl:when>
			<xsl:otherwise>
				<sp:level1>
					<paon:title>
						<xsl:for-each select="dtb:h1">
							<xsl:if test="string-length(normalize-space()) > 0">
								<sp:title>
									<xsl:apply-templates mode="meta"/>
								</sp:title>
							</xsl:if>
						</xsl:for-each>
					</paon:title>
					<paon:level1>
						<xsl:if test="dtb:*[not(contains($notFlow, local-name()))]">
							<sp:flow>
								<paon:flow>
									<xsl:apply-templates select="*[1]" mode="flow"/>
								</paon:flow>
							</sp:flow>
						</xsl:if>
						<xsl:apply-templates select="*" mode="level"/>
					</paon:level1>
				</sp:level1>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="dtb:level2" mode="level">
		<sp:level2>
			<paon:title>
				<xsl:for-each select="dtb:h2">
					<xsl:if test="string-length(normalize-space()) > 0">
						<sp:title>
							<xsl:apply-templates mode="meta"/>
						</sp:title>
					</xsl:if>
				</xsl:for-each>
			</paon:title>
			<paon:level2>
				<xsl:if test="dtb:*[not(contains($notFlow, local-name()))]">
					<sp:flow>
						<paon:flow>
							<xsl:apply-templates select="*[1]" mode="flow"/>
						</paon:flow>
					</sp:flow>
				</xsl:if>
				<xsl:apply-templates select="*" mode="level"/>
			</paon:level2>
		</sp:level2>
	</xsl:template>

	<xsl:template match="dtb:level3" mode="level">
		<sp:level3>
			<paon:title>
				<xsl:for-each select="dtb:h3">
					<xsl:if test="string-length(normalize-space()) > 0">
						<sp:title>
							<xsl:apply-templates mode="meta"/>
						</sp:title>
					</xsl:if>
				</xsl:for-each>
			</paon:title>
			<paon:level3>
				<xsl:if test="dtb:*[not(contains($notFlow, local-name()))]">
					<sp:flow>
						<paon:flow>
							<xsl:apply-templates select="*[1]" mode="flow"/>
						</paon:flow>
					</sp:flow>
				</xsl:if>
				<xsl:apply-templates select="*" mode="level"/>
			</paon:level3>
		</sp:level3>
	</xsl:template>

	<xsl:template match="dtb:level4" mode="level">
		<sp:level4>
			<paon:title>
				<xsl:for-each select="dtb:h4">
					<xsl:if test="string-length(normalize-space()) > 0">
						<sp:title>
							<xsl:apply-templates mode="meta"/>
						</sp:title>
					</xsl:if>
				</xsl:for-each>
			</paon:title>
			<paon:level4>
				<xsl:if test="dtb:*[not(contains($notFlow, local-name()))]">
					<sp:flow>
						<paon:flow>
							<xsl:apply-templates select="*[1]" mode="flow"/>
						</paon:flow>
					</sp:flow>
				</xsl:if>
				<xsl:apply-templates select="*" mode="level"/>
			</paon:level4>
		</sp:level4>
	</xsl:template>

	<xsl:template match="dtb:level5" mode="level">
		<sp:level5>
			<paon:title>
				<xsl:for-each select="dtb:h5">
					<xsl:if test="string-length(normalize-space()) > 0">
						<sp:title>
							<xsl:apply-templates mode="meta"/>
						</sp:title>
					</xsl:if>
				</xsl:for-each>
			</paon:title>
			<paon:level5>
				<xsl:if test="dtb:*[not(contains($notFlow, local-name()))]">
					<sp:flow>
						<paon:flow>
							<xsl:apply-templates select="*[1]" mode="flow"/>
						</paon:flow>
					</sp:flow>
				</xsl:if>
				<xsl:apply-templates select="*" mode="level"/>
			</paon:level5>
		</sp:level5>
	</xsl:template>

	<xsl:template match="dtb:level6" mode="level">
		<sp:level6>
			<paon:title>
				<xsl:for-each select="dtb:h6">
					<xsl:if test="string-length(normalize-space()) > 0">
						<sp:title>
							<xsl:apply-templates mode="meta"/>
						</sp:title>
					</xsl:if>
				</xsl:for-each>
			</paon:title>
			<paon:level6>
				<xsl:if test="dtb:*[not(contains($notFlow, local-name()))]">
					<sp:flow>
						<paon:flow>
							<xsl:apply-templates select="*[1]" mode="flow"/>
						</paon:flow>
					</sp:flow>
				</xsl:if>
				<xsl:apply-templates select="*" mode="level"/>
			</paon:level6>
		</sp:level6>
	</xsl:template>

	<!-- Supprimés du mode level car adressé par ailleurs (parents, notes) -->
	<xsl:template match="dtb:h1|dtb:h2|dtb:h3|dtb:h4|dtb:h5|dtb:h6|dtb:note" mode="level"/>
	<!-- Éléments supprimés de la structure -->
	<xsl:template match="dtb:imggroup" mode="level"/>

	<!-- cas d'un pagenum entre 2 niveaux en mode level,  on le skip
	  (a voir si jamais on veut quand même récupérer ce numéro de page, commenter ce template
	  pour que le pagenum soit mis en commentaire dans le résultat)
	-->
	<xsl:template match="dtb:pagenum" mode="level">
		<xsl:apply-templates select="following-sibling::*[1]" mode="level"/>
	</xsl:template>

	<!-- Ignoré si pas de level précédent (pris en mode flow). Déclenchement d'un mode flow sinon (sera en erreur mais contenu gardé pour restructuration
		NP : obligé d'ignoré pagenum dans le test sinon il est catch malgré le template au dessus
	  (peut etre un probleme sur la pondération de l'évaluation des templates dans le moteur)
	-->
	<xsl:template match="dtb:*[not(contains($notFlow, local-name())) and not(self::dtb:pagenum)]|dtb:bridgehead" mode="level">
		<xsl:choose>
			<!-- Si le noeud précédent est un level. On relance un flow (pas dans le modèle car mauvaise pratique mais le contenu est conservé -->
			<xsl:when test="preceding-sibling::*[1][containWord('level1 level2 level3 level4 level 5 level6',local-name())]">
				<sp:flow>
					<paon:flow>
						<xsl:apply-templates select="current()" mode="flow"/>
					</paon:flow>
				</sp:flow>
			</xsl:when>
		</xsl:choose>
	</xsl:template>

	<!-- condition d'arrêt du parcours en mode flow -->
	<xsl:template match="dtb:level1|dtb:level2|dtb:level3|dtb:level4|dtb:level5|dtb:level6" mode="flow"/>

	<!-- Élément ignoré en mode flow -->
	<xsl:template match="dtb:h1|dtb:h2|dtb:h3|dtb:h4|dtb:h5|dtb:h6|dtb:note" mode="flow">
		<xsl:apply-templates select="following-sibling::*[1]" mode="flow"/>
	</xsl:template>

	<!-- Flow - titre flottant -->
	<xsl:template match="dtb:bridgehead" mode="flow">
		<sp:bridgehead>
			<paon:bridgehead>
				<sp:bridgehead>
					<xsl:value-of select="."/>
				</sp:bridgehead>
			</paon:bridgehead>
		</sp:bridgehead>
		<xsl:apply-templates select="following-sibling::*[1]" mode="flow"/>
	</xsl:template>

	<!-- Flow : contenu texte -->
	<xsl:template match="dtb:*[not(contains($notFlow, local-name()))]" mode="flow">
		<xsl:choose>
			<!-- Cas d'un level sans titre... la balise est en premier -->
			<xsl:when test="count(preceding-sibling::dtb:*)=0">
				<sp:content>
					<paon:text>
						<xsl:apply-templates select="current()" mode="para"/>
					</paon:text>
				</sp:content>
			</xsl:when>
			<!-- cas d'une balise qui suit une balise titre... on recrée un bloc content
			 NP 2026/12/02 : Problème de doublon de content quand un paragrpaphe suit une note dans le dtbook
			 - remplacement notFlow par contentSplitter pour résoudre ça en attendant une refonte de la xsl
			 -->
			<xsl:when test="containWord($contentSplitter, local-name(preceding-sibling::dtb:*[1]))">
				<sp:content>
					<paon:text>
						<xsl:apply-templates select="current()" mode="para"/>
					</paon:text>
				</sp:content>
			</xsl:when>
		</xsl:choose>
		<xsl:apply-templates select="following-sibling::dtb:*[containWord($notFlow, local-name())][1]" mode="flow"/>
	</xsl:template>


	<!-- Flux texte : para suivants -->
	<xsl:template match="dtb:p" mode="para">
		<sc:para xml:space="preserve"><xsl:apply-templates mode="txt"/></sc:para>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>

	<!-- Flux texte : para suivants -->
	<xsl:template match="dtb:pagenum" mode="para">
		<sc:para xml:space="preserve"><xsl:apply-templates select="." mode="txt"/></sc:para>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>

	<!-- Flux texte : list ordonnée -->
	<xsl:template match="dtb:list[@type='ol']" mode="para">
		<sc:orderedList>
			<!-- <!ELEMENT li (%flow; | lic)* > -->
			<xsl:for-each select="dtb:li">
				<sc:listItem>
					<xsl:if test="node()[(self::text()) or containWord($inlinenoprodnote, local-name())]"> <!--and not(normalize-space(.) = '' or normalize-space(.) = ' ') -->
						<sc:para xml:space="preserve"><xsl:apply-templates select="node()[self::text() or containWord($inlinenoprodnote, local-name())]" mode="txt" /></sc:para>
					</xsl:if>
					<xsl:apply-templates select="*[containWord($blocknoimggroup, local-name())][1]" mode="para"/>
				</sc:listItem>
			</xsl:for-each>
		</sc:orderedList>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>

	<!-- Flux texte : list non ordonnée -->
	<xsl:template match="dtb:list" mode="para">
		<sc:itemizedList>
			<xsl:for-each select="dtb:li">
				<sc:listItem>
					<xsl:if test="node()[(self::text()) or containWord($inlinenoprodnote, local-name()) or self::dtb:lic]">
						<sc:para xml:space="preserve"><xsl:apply-templates select="node()[self::text() or containWord($inlinenoprodnote, local-name()) or self::dtb:lic]" mode="txt" /></sc:para>
					</xsl:if>
					<xsl:apply-templates select="*[containWord($blocknoimggroup, local-name())][1]" mode="para"/>
				</sc:listItem>
			</xsl:for-each>
		</sc:itemizedList>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>

	<!-- élément lic (composant d'un item dans la liste) : pour le moment déballée (pas de correspondance dans le modèle) -->
	<xsl:template match="dtb:lic" mode="txt" >
		<xsl:apply-templates mode="txt"/>
	</xsl:template>

	<!-- Balise cite -->
	<xsl:template match="dtb:cite" mode="para">
		<xsl:apply-templates select="*[1]" mode="para"/>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>
	<!-- Balise cite dans un paragraphe -->
	<xsl:template match="dtb:cite" mode="txt">
		<sc:phrase role="cite">
			<xsl:apply-templates mode="txt"/>
		</sc:phrase>
	</xsl:template>

	<!-- Flux texte : balise author -->
	<xsl:template match="dtb:title" mode="para">
		<sc:para xml:space="preserve"><sc:inlineStyle role="titleCite"><xsl:apply-templates mode="txt"/></sc:inlineStyle></sc:para>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>
	<xsl:template match="dtb:title" mode="txt">
		<sc:inlineStyle role="titleCite"><xsl:apply-templates mode="txt"/></sc:inlineStyle>
	</xsl:template>

	<!-- Flux texte : balise author -->
	<xsl:template match="dtb:author|dtb:auteur" mode="para">
		<sc:para xml:space="preserve"><sc:inlineStyle role="author"><xsl:apply-templates mode="txt"/></sc:inlineStyle></sc:para>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>
	<!-- Balise author dans un paragrpahe-->
	<xsl:template match="dtb:author" mode="txt">
		<sc:inlineStyle role="author"><xsl:apply-templates mode="txt"/></sc:inlineStyle>
	</xsl:template>

	<!-- Flux texte : poème
	peut contenir (title | author | hd | dateline | epigraph | byline | linegroup | line | pagenum | img | imggroup | sidebar)* -->
	<xsl:template match="dtb:poem" mode="para">
		<sc:div role="poem">
			<xsl:apply-templates select="*[1]" mode="para"/>
		</sc:div>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>
	<!-- Ignorer les linegroup (pas prevu dans le model), garder son contenu -->
	<xsl:template match="dtb:linegroup" mode="para">
		<xsl:apply-templates select="*[1]" mode="para"/>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>
	<!-- Conversion des lines en paragraphes -->
	<xsl:template match="dtb:line" mode="para">
		<sc:para xml:space="preserve"><xsl:apply-templates mode="txt"/></sc:para>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>

	<!-- Flow citation multi para -->
	<xsl:template match="dtb:blockquote" mode="para">
		<sc:div role="citation">
			<xsl:apply-templates select="*[1]" mode="para"/>
		</sc:div>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>

	<xsl:template match="dtb:epigraph" mode="para">
		<sc:div role="epigraph">
			<xsl:apply-templates select="*[1]" mode="para"/>
		</sc:div>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>

	<!-- Flow sidebar -->
	<xsl:template match="dtb:sidebar" mode="para">
		<sc:div>
			<xsl:choose>
				<xsl:when test="@render='optional'"><xsl:attribute name="role">side</xsl:attribute></xsl:when>
				<xsl:otherwise><xsl:attribute name="role">apart</xsl:attribute></xsl:otherwise>
			</xsl:choose>
			<xsl:apply-templates select="*[1]" mode="para"/>
		</sc:div>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>

	<!-- Flux texte : conditions d'arrêts -->
	<xsl:template match="dtb:level1|dtb:level2|dtb:level3|dtb:level4|dtb:level5|dtb:level6" mode="para"/>
	<xsl:template match="dtb:bridgehead" mode="para"/>

	<!-- Flux texte : éléments ignorés -->
	<!-- br inutile si balise p -->
	<xsl:template match="dtb:imggroup|dtb:note|dtb:br" mode="para">
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>

	<xsl:template match="dtb:table" mode="para">
		<sc:table>
			<xsl:apply-templates select="*[1]" mode="para"/>
		</sc:table>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>
	<xsl:template match="dtb:thead" mode="para">
		<xsl:apply-templates select="*[1]" mode="para"/>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>
	<xsl:template match="dtb:tbody" mode="para">
		<xsl:apply-templates select="*[1]" mode="para"/>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>
	<xsl:template match="dtb:colgroup" mode="para">
		<xsl:apply-templates select="*[1]" mode="para"/>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>
	<xsl:template match="dtb:col" mode="para">
		<xsl:choose>
			<!-- Taille en pourcentage (probablement issu d'un LG) -->
			<xsl:when test="substring(@width, string-length(@width), 1) = '%'">
				<sc:column>
					<xsl:attribute name="width"><xsl:value-of select="substring(@width, 1, string-length(@width) - 1)"/></xsl:attribute>
					<!-- Pas sur de l'unité a mettre, j'ai un résultat "automatique" plutot correct (qui prend tous l'espace) en mettant en pourcentage mais j'ai un doute que ce soit valable
					 A confirmer avec kelis -->
					<!-- <xsl:attribute name="width"><xsl:value-of select="@width"/></xsl:attribute> -->
				</sc:column>
			</xsl:when>
			<xsl:otherwise>
				<!-- NP 2026/12/03 : comme je ne suis pas sur a 100% des unités que peuvents contenir les "col" du dtbook
						je simplifie en changeant la taille des colonne en (100 / nbcolonne) arrondi a l'entier inférieur  -->
				<xsl:variable name="colcount" select="count(following-sibling::dtb:col) + count(preceding-sibling::dtb:col) + 1" />
				<sc:column>
					<xsl:attribute name="width"><xsl:value-of select="floor(100 div $colcount)"/></xsl:attribute>
				</sc:column>
			</xsl:otherwise>
		</xsl:choose>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>
	<xsl:template match="dtb:tr" mode="para">
		<sc:row>
			<xsl:if test="./dtb:th or ancestor::dtb:thead">
				<xsl:attribute name="role">head</xsl:attribute>
			</xsl:if>
			<xsl:apply-templates select="*[1]" mode="para"/>
		</sc:row>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>
	<xsl:template match="dtb:td|dtb:th" mode="para">
		<sc:cell>
			<xsl:if test="@rowspan">
				<xsl:attribute name="rowSpan">
					<xsl:value-of select="@rowspan"/>
				</xsl:attribute>
			</xsl:if>
			<xsl:if test="@colspan">
				<xsl:attribute name="colSpan">
					<xsl:value-of select="@colspan"/>
				</xsl:attribute>
			</xsl:if>
			<xsl:apply-templates select="*[1]" mode="para"/>
		</sc:cell>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>

	<!-- Tags internes au texte -->
	<!-- Strong -->
	<xsl:template match="dtb:strong" mode="txt">
		<sc:inlineStyle role="strong">
			<xsl:apply-templates mode="txt"/>
		</sc:inlineStyle>
	</xsl:template>
	<!-- Emphase -->
	<xsl:template match="dtb:em" mode="txt">
		<sc:inlineStyle role="emphase">
			<xsl:apply-templates mode="txt"/>
		</sc:inlineStyle>
	</xsl:template>
	<!-- sup -->
	<xsl:template match="dtb:sup" mode="txt">
		<sc:inlineStyle role="exposant">
			<xsl:apply-templates mode="txt"/>
		</sc:inlineStyle>
	</xsl:template>
	<!-- sub -->
	<xsl:template match="dtb:sub" mode="txt">
		<sc:inlineStyle role="inferieur">
			<xsl:apply-templates mode="txt"/>
		</sc:inlineStyle>
	</xsl:template>


	<!-- lettrine -->
	<xsl:template match="dtb:span[@class='let']" mode="txt">
		<xsl:apply-templates mode="txt"/>
	</xsl:template>
	<!-- smallcaps (texte a convertir en majuscule-->
	<xsl:template match="dtb:span[@class='smallcaps']" mode="txt">
		<sc:inlineStyle role="smallcaps">
			<xsl:apply-templates mode="txt"/>
		</sc:inlineStyle>
	</xsl:template>
    <xsl:template match="dtb:span[@class='alternative']" mode="txt">
        <sc:phrase role="alternative">
            <paon:alttext xml:space="default">
                <xsl:if test="@pa:altphonemes|@pa:alttext">
                    <sp:altAUDIO>
                        <xsl:if test="@pa:altphonemes">
                            <sp:phonemes><xsl:value-of select="@pa:altphonemes"/></sp:phonemes>
                        </xsl:if>
                        <xsl:if test="@pa:alttext">
                            <sp:texte><xsl:value-of select="@pa:alttext"/></sp:texte>
                        </xsl:if>
                    </sp:altAUDIO>
                </xsl:if>
                <xsl:if test="@pa:altbrl">
                    <sp:altBRL><xsl:value-of select="@pa:altbrl"/></sp:altBRL>
                </xsl:if>
                <xsl:if test="@pa:protecbrl">
                    <sp:protecBRL><xsl:value-of select="@pa:protecbrl"/></sp:protecBRL>
                </xsl:if>
            </paon:alttext>
            <xsl:apply-templates mode="txt"/>
        </sc:phrase>
    </xsl:template>
	<!-- Abreviation -->
	<xsl:template match="dtb:abbr" mode="txt">
		<sc:inlineStyle role="abreviation">
			<paon:contentM>
				<sp:title>
					<xsl:value-of select="@title"/>
				</sp:title>
			</paon:contentM>
			<xsl:apply-templates mode="txt"/>
		</sc:inlineStyle>
	</xsl:template>
	<!-- lien -->
	<xsl:template match="dtb:a" mode="txt">
		<sc:inlineStyle role="url">
			<paon:url>
				<sp:url>
					<xsl:value-of select="@href"/>
				</sp:url>
				<xsl:if test="@title">
					<sp:title>
						<xsl:value-of select="@title"/>
					</sp:title>
				</xsl:if>
			</paon:url>
			<xsl:apply-templates mode="txt"/>
		</sc:inlineStyle>
	</xsl:template>

	<!-- br remplacé par espace -->
	<xsl:template match="dtb:br" mode="txt">
		<xsl:text> </xsl:text>
	</xsl:template>

	<!-- Pour les URL dans les dtbook reimportés, supprimé les span de lnk-->
	<xsl:template match="dtb:span[@class='lnk']" mode="txt">
		<xsl:apply-templates mode="txt"/>
	</xsl:template>
    <xsl:template match="dtb:span[@class='author_is ']" mode="txt">
        <sc:inlineStyle role="author"><xsl:apply-templates mode="txt"/></sc:inlineStyle>
    </xsl:template>

	<!-- on ignore les tags w -->
	<xsl:template match="dtb:w" mode="txt">
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="dtb:pagenum" mode="txt">
		<sc:emptyLeaf role="pageNumber">
			<paon:pageNumber>
				<sp:pageNumber>
					<xsl:apply-templates mode="txt"/>
				</sp:pageNumber>
			</paon:pageNumber>
		</sc:emptyLeaf>
	</xsl:template>

	<!-- Accronym -->
	<xsl:template match="dtb:acronym" mode="txt">
		<sc:inlineStyle role="acronym">
			<paon:contentM>
				<sp:title>
					<xsl:value-of select="@title"/>
				</sp:title>
				<sp:pronounce>
					<xsl:value-of select="returnFirst(@pronounce, 'no')"/>
				</sp:pronounce>
			</paon:contentM>
			<xsl:apply-templates mode="txt"/>
		</sc:inlineStyle>
	</xsl:template>
	<!-- note noteref -->
	<xsl:template match="dtb:noteref" mode="txt">
		<xsl:variable name="ref" select="substring(@idref, 2)"/>
		<sc:emptyLeaf role="note">
			<paon:note>
				<sp:content>
					<paon:text>
						<xsl:apply-templates select="//dtb:note[@id=$ref]/*[1]" mode="para"/>
					</paon:text>
				</sp:content>
			</paon:note>
		</sc:emptyLeaf>
	</xsl:template>
	<xsl:template match="dtb:note"/>
	<!-- recopie du flux texte -->
	<xsl:template match="text()" mode="txt">
		<xsl:value-of select="."/>
	</xsl:template>

	<!-- Recopie des balises inconnues en commentaire pour affiner la XSL -->
	<xsl:template match="@*|node()">
		<xsl:choose>
			<xsl:when test="self::processing-instruction()"/>
			<xsl:when test="self::text()">
				<xsl:copy/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:text disable-output-escaping="yes">&lt;!-- </xsl:text>
				<xsl:copy>
					<xsl:apply-templates select="@*|node()" mode="copy"/>
				</xsl:copy>
				<xsl:text disable-output-escaping="yes"> --&gt;</xsl:text>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- Recopie des balises inconnues en commentaire pour affiner la XSL -->
	<xsl:template match="*" mode="level">
		<xsl:text disable-output-escaping="yes">&lt;!-- </xsl:text>
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="copy"/>
		</xsl:copy>
		<xsl:text disable-output-escaping="yes"> --&gt;</xsl:text>
	</xsl:template>

	<!-- En mode flow, on ignore et passe en suivant (la recopie est faite au niveau level) -->
	<xsl:template match="*" mode="flow">
		<xsl:apply-templates select="following-sibling::*[1]" mode="flow"/>
	</xsl:template>

	<!-- en mode para, on recopie le flux texte dans un para avec inlineStyle erreur et tag error pour croix rouge -->
	<xsl:template match="*" mode="para">
		<sc:para xml:space="preserve"><sc:inlineStyle role="error">[Balise:<xsl:value-of select="local-name()"/>]
			<error/><xsl:value-of select="normalize-space()"/></sc:inlineStyle></sc:para>
		<xsl:apply-templates select="following-sibling::*[1]" mode="para"/>
	</xsl:template>

	<!-- en mode txt, on recopie le flux texte dans un inlineStyle erreur avec tag error pour croix rouge -->
	<xsl:template match="*" mode="txt">
		<sc:inlineStyle role="error"><error/>[Balise:<xsl:value-of select="local-name()"/>]<xsl:value-of select="normalize-space()"/>
		</sc:inlineStyle>
	</xsl:template>


	<xsl:template match="@*|node()" mode="copy">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="copy"/>
		</xsl:copy>
	</xsl:template>

	<!-- suppression balises traitées par adressage direct (comme head ou h1...) -->
	<xsl:template match="dtb:h1|dtb:h2|dtb:h3|dtb:h4|dtb:h5|dtb:h6"/>
</xsl:stylesheet>
