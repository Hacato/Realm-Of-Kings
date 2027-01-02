--scripted by AsahiRei
Duel.LoadScript("yuyuyu-utility.lua")
local s,id=GetID()
local SET_YUYUYU=0x902
function s.initial_effect(c)
    --pendulum summon
    Pendulum.AddProcedure(c)
    --search & gain LP
    c:RegisterEffect(YuYuYu.DestroyPendulumEffect(c,aux.Stringid(id,0),{category=CATEGORY_DRAW,hopt=id,target=s.drtg,effect=s.drop,setoperationinfo=s.opinfo}))
    c:RegisterEffect(YuYuYu.DestroyEffect(c,aux.Stringid(id,2),{category=CATEGORY_DRAW,hopt=id,target=s.drtg2,operation=s.drop2}))
    -- Once per turn, during this Ritual Summoned card's attack
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,1))
    e1:SetCategory(CATEGORY_ATKCHANGE)
    e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
    e1:SetCode(EVENT_BATTLE_START)
    e1:SetCondition(s.atkcon)
    e1:SetOperation(s.atkop)
    c:RegisterEffect(e1)
end
s.listed_series={SET_YUYUYU}
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
end
function s.opinfo(e,tp,eg,ep,ev,re,r,rp)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.Draw(tp,1,REASON_EFFECT)~=0 then
		Duel.DiscardHand(tp,aux.TRUE,1,1,REASON_EFFECT+REASON_DISCARD)
	end
end
function s.drtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
end
function s.drop2(e,tp,eg,ep,ev,re,r,rp)
	Duel.Draw(tp,1,REASON_EFFECT)
end
function s.atkcon(e)
    local c=e:GetHandler()
    return Duel.GetAttacker()==c and c:IsRitualSummoned() and Duel.GetFlagEffect(c:GetControler(),id)==0
end
function s.atkop(e,tp)
    local c=e:GetHandler()
    Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
    local f=Effect.CreateEffect(c)
    f:SetType(EFFECT_TYPE_SINGLE)
    f:SetCode(EFFECT_UPDATE_ATTACK)
    f:SetValue(1000)
    f:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE)
    c:RegisterEffect(f)
end
