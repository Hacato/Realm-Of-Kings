--Double Cloth Psychic Armor
local s,id=GetID()
function s.initial_effect(c)
    --Only this Tribute Summoned incarnation's monster effects are protected.
    local ep=Effect.CreateEffect(c)
    ep:SetType(EFFECT_TYPE_SINGLE)
    ep:SetCode(EFFECT_CANNOT_DISABLE)
    ep:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
    ep:SetRange(LOCATION_MZONE)
    ep:SetCondition(s.condition)
    ep:SetValue(1)
    c:RegisterEffect(ep)
    local en=Effect.CreateEffect(c)
    en:SetType(EFFECT_TYPE_FIELD)
    en:SetCode(EFFECT_CANNOT_INACTIVATE)
    en:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    en:SetRange(LOCATION_MZONE)
    en:SetCondition(s.condition)
    en:SetValue(s.chainfilter)
    c:RegisterEffect(en)
    local ed=en:Clone()
    ed:SetCode(EFFECT_CANNOT_DISEFFECT)
    c:RegisterEffect(ed)
    --Damage and destroy
    local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DAMAGE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e3:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e3:SetTarget(s.damtg)
	e3:SetOperation(s.damop)
	c:RegisterEffect(e3)
    --Set from deck
    local e4=Effect.CreateEffect(c)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DESTROYED)
    e4:SetCountLimit(1,id)
	e4:SetCondition(s.setcon)
    e4:SetTarget(s.settg)
	e4:SetOperation(s.setop)
	c:RegisterEffect(e4)
end
s.listed_series={0xf102}
function s.condition(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_TRIBUTE)
end
function s.chainfilter(e,ct)
    local te=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT)
    return te and te:GetHandler()==e:GetHandler() and te:IsMonsterEffect()
end
--Damage and destroy
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
    local bc=e:GetHandler():GetBattleTarget()
    if chk==0 then return bc~=nil and bc:IsControler(1-tp) end
    Duel.SetTargetPlayer(1-tp)
    Duel.SetTargetParam(math.max(0,bc:GetAttack()))
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,math.max(0,bc:GetAttack()))
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,Group.FromCards(bc,e:GetHandler()),2,0,0)
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local bc=c:GetBattleTarget()
    local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
    if not c:IsRelateToBattle() or not bc or not bc:IsRelateToBattle() then return end
    if Duel.Damage(p,d,REASON_EFFECT)>0 then
        Duel.BreakEffect()
        Duel.Destroy(Group.FromCards(bc,c),REASON_EFFECT)
    end
end
--Set from deck
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT) and re and re:GetHandler():IsSetCard(0xf102)
end
function s.setfilter(c)
	return c:IsSetCard(0xf102) and c:IsType(TYPE_TRAP+TYPE_SPELL) and c:IsSSetable()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local tc=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if tc then
		Duel.SSet(tp,tc)
    end
end