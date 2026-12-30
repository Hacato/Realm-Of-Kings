--CREATION-Eyes Celestial Dragon
local s,id,o=GetID()
function s.initial_effect(c)
	Xyz.AddProcedure(c,nil,6,2)--,s.ovfilter,aux.Stringid(s,0),2,s.xyzop)
	c:EnableReviveLimit()
	--You can also Xyz Summon this card by using 2 scale 8 monsters from your pendulum zone as material. 
	local e0=Effect.CreateEffect(c)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.xyzcon)
	e0:SetOperation(s.xyzop)
	e0:SetValue(SUMMON_TYPE_XYZ)
	c:RegisterEffect(e0)
	--When this card is Xyz Summoned, excavate the top 5 cards of your deck, if there is at least 1 "CREATION" Pendulum Monster in the excavated cards add up to 2 of those monsters to your hand then return the rest to your deck in any order. If not, send the excavated cards to the GY.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(function(e) return e:GetHandler():IsXyzSummoned() end)
	e1:SetTarget(s.mttg)
	e1:SetOperation(s.mtop)
	c:RegisterEffect(e1)
	--If this card is involved in battle, you can use 1 material: destroy all cards in the pendulum zones and if you do this card gains 300 ATK/DEF for the combined scale of all destroyed monsters, then, all monsters you control gain 100 ATK/DEF for the combined scale of all destroyed monsters.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_START)
	e2:SetCost(s.desco)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end
function s.xyzcon(e,c,og)
 if c==nil then return true end
 if c:IsFaceup() then return false end
 local tp=c:GetControler()
 local a,b=Duel.GetFieldCard(tp,LOCATION_PZONE,0),Duel.GetFieldCard(tp,LOCATION_PZONE,1)
 return a and b and a:IsFaceup() and b:IsFaceup() and a:IsType(TYPE_PENDULUM) and b:IsType(TYPE_PENDULUM)
  and a:GetScale()==6 and b:GetScale()==6 and a:IsCanBeXyzMaterial(c,tp) and b:IsCanBeXyzMaterial(c,tp)
  and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function s.xyzop(e,tp,eg,ep,ev,re,r,rp,c,og)
 local a,b=Duel.GetFieldCard(tp,LOCATION_PZONE,0),Duel.GetFieldCard(tp,LOCATION_PZONE,1)
 local g=Group.FromCards(a,b)
 c:SetMaterial(g)
 Duel.Overlay(c,g,true)
end
function s.selfil(c)
	return c:IsSetCard(0x8df) and (c:IsType(TYPE_PENDULUM) and c:IsType(TYPE_MONSTER))
end
function s.mttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=5
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,0,LOCATION_DECK)
end
function s.mtop(e,tp,eg,ep,ev,re,r,rp)
	Duel.ConfirmDecktop(tp,5)
	local g=Duel.GetDecktopGroup(tp,5)
	if #g<5 then return end

	local sg=Group.CreateGroup()
	if g:IsExists(s.selfil,1,nil) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local eligible=g:Filter(s.selfil,nil):Filter(Card.IsAbleToHand,nil)
		if #eligible>0 then sg=eligible:Select(tp,1,2,nil) end
		if #sg>0 then
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,sg)
			Duel.ShuffleHand(tp)
			g:Sub(sg)   -- remove the cards that went to hand
		end
	else
		Duel.SendtoGrave(g,REASON_EFFECT)
		return
	end

	-- Return the remaining cards to the top in the order the player chooses
	if #g>0 then
		Duel.SortDecktop(tp,tp,#g)
	end
end
--If this card is involved in battle, you can use 1 material: destroy all cards in the pendulum zones and if you do this card gains 300 ATK/DEF for the combined scale of all destroyed monsters, then, all monsters you control gain 100 ATK/DEF for the combined scale of all destroyed monsters, until the end of the turn.
function s.desco(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
  e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_PZONE,LOCATION_PZONE,1,nil) end
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_PZONE,LOCATION_PZONE,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,#sg,0,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_PZONE,LOCATION_PZONE,nil)
	local scales={}
	for tc in sg:Iter() do scales[tc]=tc:GetScale() end
	local ct=Duel.Destroy(sg,REASON_EFFECT)
	if ct==0 then return end
	local atk=0
	for tc in Duel.GetOperatedGroup():Iter() do atk=atk+(scales[tc] or 0) end
	Duel.BreakEffect()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+0x1fe0000+RESET_PHASE+PHASE_END)
		e1:SetValue(atk*300)
		c:RegisterEffect(e1)
		local e3=e1:Clone()
		e3:SetCode(EFFECT_UPDATE_DEFENSE)
		c:RegisterEffect(e3)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetTargetRange(LOCATION_MZONE,0)
		e2:SetValue(atk*100)
		e2:SetReset(RESET_PHASE|PHASE_END)
		Duel.RegisterEffect(e2,tp)
		local e4=e2:Clone()
		e4:SetCode(EFFECT_UPDATE_DEFENSE)
		Duel.RegisterEffect(e4,tp)
	end
end