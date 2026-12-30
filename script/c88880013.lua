--CREATION-Eyes World Dragon
local s,id,o=GetID()
function s.initial_effect(c)
	Xyz.AddProcedure(c,nil,4,2)--,s.ovfilter,aux.Stringid(s,0),2,s.xyzop)
	c:EnableReviveLimit()
	--You can also Xyz Summon this card by using 2 scale 4 monsters from your pendulum zone as material. 
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.xyzcon)
	e0:SetOperation(s.xyzop)
	e0:SetValue(SUMMON_TYPE_XYZ)
	c:RegisterEffect(e0)
	--This card gains 500 ATK/DEF for each Pendulum monster in the Pendulum Zones.
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.adval)
	c:RegisterEffect(e1)
	local ed=e1:Clone()
	ed:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(ed)
	--You can detach 1 material from this card; destroy all cards in your Pendulum Zone, and if you do, this card gains 500 ATK for each card destroyed by this effect, also, all monsters you control gain 100 ATK for the combined Scales of all monsters destroyed by this effect, until the end of this turn. You can only activate this effect of "CREATION-Eyes World Dragon" once per turn.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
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
  and a:GetScale()==4 and b:GetScale()==4 and a:IsCanBeXyzMaterial(c,tp) and b:IsCanBeXyzMaterial(c,tp)
  and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function s.xyzop(e,tp,eg,ep,ev,re,r,rp,c,og)
 local a,b=Duel.GetFieldCard(tp,LOCATION_PZONE,0),Duel.GetFieldCard(tp,LOCATION_PZONE,1)
 local g=Group.FromCards(a,b)
 c:SetMaterial(g)
 Duel.Overlay(c,g,true)
end
function s.adval(e,c)
	return Duel.GetFieldGroupCount(0,LOCATION_PZONE,LOCATION_PZONE)*500 
end
--You can detach 1 material from this card; destroy all cards in your Pendulum Zone, and if you do, this card gains 500 ATK for each card destroyed by this effect, also, all monsters you control gain 100 ATK for the combined Scales of all monsters destroyed by this effect, until the end of this turn. You can only activate this effect of "CREATION-Eyes World Dragon" once per turn.
function s.desco(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
  e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_PZONE,0,1,nil) end
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_PZONE,0,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,#sg,0,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_PZONE,0,nil)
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
		e1:SetValue(ct*500)
		c:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetTargetRange(LOCATION_MZONE,0)
		e2:SetValue(atk*100)
		e2:SetReset(RESET_PHASE|PHASE_END)
		Duel.RegisterEffect(e2,tp)
	end
end